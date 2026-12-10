import { cert, getApps, initializeApp } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';
import { pool } from './db.js';

const validTypes = new Set([
  'nouvelle_demande',
  'message',
  'confirmation',
  'rappel',
  'termine',
]);
const algeriaTimeZone = 'Africa/Algiers';
let messaging;
let missingCredentialsLogged = false;

export async function ensureNotificationSchema() {
  await pool.query(
    'ALTER TABLE public.jetons_appareil ALTER COLUMN jetonfcm TYPE text',
  );
  await pool.query(`
    CREATE TABLE IF NOT EXISTS public.notification_outbox (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
      utilisateurid uuid NOT NULL REFERENCES public.utilisateurs(id)
        ON DELETE CASCADE,
      serviceid uuid REFERENCES public.services(id) ON DELETE SET NULL,
      type text NOT NULL CHECK (type IN (
        'nouvelle_demande', 'message', 'confirmation', 'rappel', 'termine'
      )),
      titre text NOT NULL,
      corps text NOT NULL,
      creele timestamptz NOT NULL DEFAULT now(),
      prochaine_tentative timestamptz NOT NULL DEFAULT now(),
      tentatives integer NOT NULL DEFAULT 0,
      livreele timestamptz,
      synchronisee timestamptz,
      lule timestamptz
    )
  `);
  await pool.query(
    `ALTER TABLE public.notification_outbox
     ADD COLUMN IF NOT EXISTS synchronisee timestamptz`,
  );
  await pool.query(
    `ALTER TABLE public.notification_outbox
     ADD COLUMN IF NOT EXISTS lule timestamptz`,
  );
  await pool.query(`
    CREATE INDEX IF NOT EXISTS idx_notification_outbox_pending
    ON public.notification_outbox (prochaine_tentative, creele)
    WHERE livreele IS NULL
  `);
  await pool.query(`
    CREATE TABLE IF NOT EXISTS public.notification_reminders (
      demandeid uuid PRIMARY KEY REFERENCES public.demandes_service(id)
        ON DELETE CASCADE,
      programmeele timestamptz NOT NULL,
      traiteele timestamptz
    )
  `);
  await pool.query(`
    CREATE INDEX IF NOT EXISTS idx_notification_reminders_due
    ON public.notification_reminders (programmeele)
    WHERE traiteele IS NULL
  `);
}

export async function enqueueNotification(client, {
  recipientId,
  serviceId = null,
  type,
  title,
  body,
}) {
  if (!validTypes.has(type)) {
    throw new TypeError(`Unsupported notification type: ${type}`);
  }
  await client.query(
    `INSERT INTO public.notification_outbox
       (utilisateurid, serviceid, type, titre, corps)
     VALUES ($1, $2, $3, $4, $5)`,
    [recipientId, serviceId, type, title, body],
  );
}

export async function scheduleRequestReminder(client, demandeId) {
  await client.query(
    `INSERT INTO public.notification_reminders (demandeid, programmeele)
     SELECT id,
            ((datesouhaitee - 1)::timestamp AT TIME ZONE $2)
              + INTERVAL '9 hours'
     FROM public.demandes_service
     WHERE id = $1 AND datesouhaitee IS NOT NULL
     ON CONFLICT (demandeid) DO UPDATE
       SET programmeele = EXCLUDED.programmeele, traiteele = NULL`,
    [demandeId, algeriaTimeZone],
  );
}

function firebaseMessaging() {
  if (messaging) return messaging;
  const rawServiceAccount = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  if (!rawServiceAccount) {
    if (!missingCredentialsLogged) {
      console.warn(
        'FCM delivery is disabled until FIREBASE_SERVICE_ACCOUNT_JSON is configured.',
      );
      missingCredentialsLogged = true;
    }
    return null;
  }

  let serviceAccount;
  try {
    serviceAccount = JSON.parse(rawServiceAccount);
  } catch (error) {
    throw new Error('FIREBASE_SERVICE_ACCOUNT_JSON must be valid JSON.', {
      cause: error,
    });
  }
  if (typeof serviceAccount.private_key === 'string') {
    serviceAccount.private_key = serviceAccount.private_key.replace(/\\n/g, '\n');
  }

  const appName = 'mool-e-task-notifications';
  const app = getApps().find((candidate) => candidate.name === appName)
    ?? initializeApp({ credential: cert(serviceAccount) }, appName);
  messaging = getMessaging(app);
  return messaging;
}

export async function processDueReminders() {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const due = await client.query(
      `SELECT r.demandeid, d.demandeurid, d.prestataireid, d.serviceid,
              d.statut, d.datesouhaitee, s.titre AS servicetitre
       FROM public.notification_reminders r
       JOIN public.demandes_service d ON d.id = r.demandeid
       JOIN public.services s ON s.id = d.serviceid
       WHERE r.traiteele IS NULL AND r.programmeele <= NOW()
       ORDER BY r.programmeele
       LIMIT 50
       FOR UPDATE OF r SKIP LOCKED`,
    );
    const localDate = await client.query(
      `SELECT (NOW() AT TIME ZONE $1)::date AS aujourd_hui`,
      [algeriaTimeZone],
    );
    const today = localDate.rows[0]?.aujourd_hui;

    for (const reminder of due.rows) {
      const serviceDate = reminder.datesouhaitee instanceof Date
        ? reminder.datesouhaitee.toISOString().slice(0, 10)
        : String(reminder.datesouhaitee).slice(0, 10);
      const todayDate = today instanceof Date
        ? today.toISOString().slice(0, 10)
        : String(today).slice(0, 10);
      if (reminder.statut === 'acceptee' && serviceDate > todayDate) {
        const title = 'Rappel';
        const body = `Rappel : votre service « ${reminder.servicetitre} » est prévu demain.`;
        for (const recipientId of new Set([
          reminder.demandeurid,
          reminder.prestataireid,
        ])) {
          await enqueueNotification(client, {
            recipientId,
            serviceId: reminder.serviceid,
            type: 'rappel',
            title,
            body,
          });
        }
      } else if (reminder.statut === 'en_attente' && serviceDate > todayDate) {
        await client.query(
          `UPDATE public.notification_reminders
           SET programmeele = NOW() + INTERVAL '15 minutes'
           WHERE demandeid = $1`,
          [reminder.demandeid],
        );
        continue;
      }
      await client.query(
        `UPDATE public.notification_reminders
         SET traiteele = NOW()
         WHERE demandeid = $1`,
        [reminder.demandeid],
      );
    }
    await client.query('COMMIT');
    return due.rows.length;
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    client.release();
  }
}

async function dispatchPendingNotifications() {
  const fcm = firebaseMessaging();
  if (!fcm) return 0;

  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const pending = await client.query(
      `SELECT id, utilisateurid, serviceid, type, titre, corps
       FROM public.notification_outbox
       WHERE livreele IS NULL AND prochaine_tentative <= NOW()
       ORDER BY creele
       LIMIT 20
       FOR UPDATE SKIP LOCKED`,
    );

    for (const notification of pending.rows) {
      const tokenRows = await client.query(
        `SELECT jetonfcm FROM public.jetons_appareil
         WHERE utilisateurid = $1`,
        [notification.utilisateurid],
      );
      const tokens = [...new Set(
        tokenRows.rows.map((row) => row.jetonfcm).filter(Boolean),
      )];
      if (tokens.length === 0) {
        await client.query(
          `UPDATE public.notification_outbox
           SET tentatives = tentatives + 1,
               prochaine_tentative = NOW() + INTERVAL '15 minutes'
           WHERE id = $1`,
          [notification.id],
        );
        continue;
      }

      try {
        const response = await fcm.sendEachForMulticast({
          tokens,
          notification: {
            title: notification.titre,
            body: notification.corps,
          },
          data: {
            eventId: notification.id,
            recipientId: notification.utilisateurid,
            serviceId: notification.serviceid ?? '',
            type: notification.type,
            title: notification.titre,
            body: notification.corps,
          },
          android: { priority: 'high' },
          webpush: {
            headers: { Urgency: 'high' },
            notification: { icon: '/icons/Icon-192.png' },
          },
        });

        const invalidTokens = [];
        let retryableFailure = false;
        response.responses.forEach((result, index) => {
          if (result.success) return;
          const code = result.error?.code;
          if (
            code === 'messaging/registration-token-not-registered' ||
            code === 'messaging/invalid-registration-token'
          ) {
            invalidTokens.push(tokens[index]);
          } else {
            retryableFailure = true;
            console.error('FCM notification delivery failed.', {
              notificationId: notification.id,
              code,
              message: result.error?.message,
            });
          }
        });
        if (invalidTokens.length > 0) {
          await client.query(
            `DELETE FROM public.jetons_appareil
             WHERE jetonfcm = ANY($1::text[])`,
            [invalidTokens],
          );
        }

        if (response.successCount > 0 || !retryableFailure) {
          await client.query(
            `UPDATE public.notification_outbox
             SET livreele = NOW(), tentatives = tentatives + 1
             WHERE id = $1`,
            [notification.id],
          );
        } else {
          await client.query(
            `UPDATE public.notification_outbox
             SET tentatives = tentatives + 1,
                 prochaine_tentative = NOW() + INTERVAL '5 minutes'
             WHERE id = $1`,
            [notification.id],
          );
        }
      } catch (error) {
        console.error('FCM notification delivery failed.', {
          notificationId: notification.id,
          message: error.message,
        });
        await client.query(
          `UPDATE public.notification_outbox
           SET tentatives = tentatives + 1,
               prochaine_tentative = NOW() + INTERVAL '5 minutes'
           WHERE id = $1`,
          [notification.id],
        );
      }
    }
    await client.query('COMMIT');
    return pending.rows.length;
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    client.release();
  }
}

export function startNotificationWorker() {
  let running = false;
  const tick = async () => {
    if (running) return;
    running = true;
    try {
      await processDueReminders();
      await dispatchPendingNotifications();
    } catch (error) {
      console.error('Notification worker failed.', {
        message: error.message,
      });
    } finally {
      running = false;
    }
  };
  void tick();
  const timer = setInterval(tick, 15_000);
  timer.unref();
  return () => clearInterval(timer);
}
