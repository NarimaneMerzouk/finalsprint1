import 'dotenv/config';
import bcrypt from 'bcryptjs';
import cors from 'cors';
import express from 'express';
import { rateLimit } from 'express-rate-limit';
import helmet from 'helmet';
import { createAccessToken, optionalAuth, requireAuth, requireSelf } from './auth.js';
import { pool } from './db.js';
import {
  enqueueNotification,
  scheduleRequestReminder,
} from './notifications.js';

class ApiError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

const app = express();
app.set('trust proxy', 1);
const configuredOrigins = (process.env.CORS_ORIGINS ?? '')
  .split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);

function isAllowedOrigin(origin) {
  if (!origin) return true;
  if (configuredOrigins.includes(origin)) return true;
  return process.env.NODE_ENV !== 'production' &&
    /^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin);
}

function numberParam(value, fallback, min, max) {
  const parsed = value == null ? fallback : Number(value);
  if (!Number.isInteger(parsed) || parsed < min || parsed > max) {
    throw new ApiError(400, `Expected a number between ${min} and ${max}.`);
  }
  return parsed;
}

function requiredString(value, label, maxLength = 4000) {
  if (typeof value !== 'string' || value.trim().length === 0) {
    throw new ApiError(400, `${label} is required.`);
  }
  if (value.length > maxLength) {
    throw new ApiError(400, `${label} is too long.`);
  }
  return value.trim();
}

function optionalDate(value) {
  if (value == null || value === '') return null;
  if (
    typeof value !== 'string' ||
    !/^\d{4}-\d{2}-\d{2}$/.test(value) ||
    Number.isNaN(Date.parse(`${value}T00:00:00Z`))
  ) {
    throw new ApiError(400, 'dateSouhaitee must use YYYY-MM-DD format.');
  }
  return value;
}

function publicUser(row) {
  return {
    id: row.id,
    nom: row.nom,
    prenom: row.prenom,
    courriel: row.courriel,
    numerotelephone: row.numerotelephone,
    wilayaid: row.wilayaid,
    communeid: row.communeid,
    biographie: row.biographie,
    estprestatairefondateur: row.estprestatairefondateur,
    creele: row.creele,
  };
}

app.disable('x-powered-by');
app.use(helmet());
app.use(cors({
  origin(origin, callback) {
    callback(null, isAllowedOrigin(origin));
  },
  methods: ['GET', 'POST', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));
app.use(express.json({ limit: '1mb' }));
app.use(rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 300,
  standardHeaders: 'draft-8',
  legacyHeaders: false,
}));

const authRateLimit = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 10,
  standardHeaders: 'draft-8',
  legacyHeaders: false,
  message: { error: 'Too many sign-in attempts. Try again later.' },
});

app.get('/health', async (_req, res) => {
  await pool.query('SELECT 1');
  res.json({ status: 'ok' });
});

app.post('/api/auth/register', authRateLimit, async (req, res) => {
  const prenom = requiredString(req.body.prenom, 'First name', 100);
  const nom = requiredString(req.body.nom, 'Last name', 100);
  const courriel = requiredString(req.body.courriel, 'Email', 254).toLowerCase();
  const password = requiredString(req.body.password, 'Password', 200);
  const numeroTelephone = requiredString(req.body.numeroTelephone, 'Phone', 40);
  const wilayaId = numberParam(req.body.wilayaId, 16, 1, 1000);
  const communeId = req.body.communeId == null
    ? null
    : numberParam(req.body.communeId, null, 1, 100_000);
  const emailPattern = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  if (!emailPattern.test(courriel)) {
    throw new ApiError(400, 'Enter a valid email address.');
  }
  if (password.length < 6) {
    throw new ApiError(400, 'Password must be at least 6 characters.');
  }

  const passwordHash = await bcrypt.hash(password, 12);
  let client;
  try {
    client = await pool.connect();
    await client.query('BEGIN');
    const result = await client.query(
      `INSERT INTO public.utilisateurs
         (nom, prenom, courriel, empreintemotdepasse, numerotelephone,
          wilayaid, communeid, biographie, estprestatairefondateur, langue,
          courrielverifie)
       VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, 'fr', true)
       RETURNING id, nom, prenom, courriel, numerotelephone, wilayaid,
                 communeid, biographie, estprestatairefondateur, creele`,
      [
        nom,
        prenom,
        courriel,
        passwordHash,
        numeroTelephone,
        wilayaId,
        communeId,
        typeof req.body.biographie === 'string' ? req.body.biographie : null,
        req.body.estPrestataire === true,
      ],
    );
    const user = publicUser(result.rows[0]);
    await client.query('COMMIT');
    return res.status(201).json({
      user,
      token: createAccessToken(user.id),
    });
  } catch (error) {
    if (client) {
      try {
        await client.query('ROLLBACK');
      } catch (rollbackError) {
        console.error('Failed to roll back registration transaction.', {
          code: rollbackError?.code,
          message: rollbackError?.message,
        });
      }
    }
    if (error.code === '23505') {
      throw new ApiError(409, 'An account already exists for this email.');
    }
    throw error;
  } finally {
    client?.release();
  }
});

app.post('/api/auth/login', authRateLimit, async (req, res) => {
  const courriel = requiredString(req.body.courriel, 'Email', 254).toLowerCase();
  const password = requiredString(req.body.password, 'Password', 200);
  const result = await pool.query(
    `SELECT id, nom, prenom, courriel, empreintemotdepasse,
            numerotelephone, wilayaid, communeid, biographie,
            estprestatairefondateur, creele
     FROM public.utilisateurs
     WHERE courriel = $1
     LIMIT 1`,
    [courriel],
  );
  const row = result.rows[0];
  if (!row || !(await bcrypt.compare(password, row.empreintemotdepasse))) {
    throw new ApiError(401, 'Email or password is incorrect.');
  }
  const user = publicUser(row);
  return res.json({ user, token: createAccessToken(user.id) });
});

app.get('/api/auth/me', requireAuth, async (req, res) => {
  const result = await pool.query(
    `SELECT id, nom, prenom, courriel, numerotelephone, wilayaid,
           communeid, biographie, estprestatairefondateur, creele
     FROM public.utilisateurs
    WHERE id = $1
     LIMIT 1`,
    [req.auth.userId],
  );
  if (!result.rows[0]) throw new ApiError(401, 'Please sign in again.');
  return res.json({ user: result.rows[0] });
});

app.post('/api/devices/fcm-token', requireAuth, async (req, res) => {
  const token = requiredString(req.body.token, 'FCM token', 4096);
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    await client.query(
      'DELETE FROM public.jetons_appareil WHERE jetonfcm = $1',
      [token],
    );
    await client.query(
      `INSERT INTO public.jetons_appareil (utilisateurid, jetonfcm)
       VALUES ($1, $2)`,
      [req.auth.userId, token],
    );
    await client.query('COMMIT');
    return res.status(204).end();
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    client.release();
  }
});

app.delete('/api/devices/fcm-token', requireAuth, async (req, res) => {
  const token = requiredString(req.body.token, 'FCM token', 4096);
  await pool.query(
    `DELETE FROM public.jetons_appareil
     WHERE utilisateurid = $1 AND jetonfcm = $2`,
    [req.auth.userId, token],
  );
  return res.status(204).end();
});

app.patch('/api/users/me', requireAuth, async (req, res) => {
  const prenom = requiredString(req.body.prenom, 'First name', 100);
  const nom = requiredString(req.body.nom, 'Last name', 100);
  const numeroTelephone = requiredString(req.body.numeroTelephone, 'Phone', 20);
  const wilayaId = numberParam(req.body.wilayaId, null, 1, 1000);
  const communeId = req.body.communeId == null
    ? null
    : numberParam(req.body.communeId, null, 1, 100_000);

  if (communeId != null) {
    const commune = await pool.query(
      'SELECT id FROM public.communes WHERE id = $1 AND wilayaid = $2 LIMIT 1',
      [communeId, wilayaId],
    );
    if (!commune.rows[0]) {
      throw new ApiError(400, 'The selected commune is not in this wilaya.');
    }
  }

  const result = await pool.query(
    `UPDATE public.utilisateurs
     SET prenom = $1, nom = $2, numerotelephone = $3,
         wilayaid = $4, communeid = $5
     WHERE id = $6
     RETURNING id, nom, prenom, courriel, numerotelephone, wilayaid,
               communeid, biographie, estprestatairefondateur, creele`,
    [prenom, nom, numeroTelephone, wilayaId, communeId, req.auth.userId],
  );
  if (!result.rows[0]) throw new ApiError(404, 'User not found.');
  return res.json({ user: result.rows[0] });
});

app.get('/api/users/:id', requireAuth, requireSelf, async (req, res) => {
  const result = await pool.query(
    `SELECT id, nom, prenom, courriel, numerotelephone, wilayaid,
           communeid, biographie, estprestatairefondateur, creele
     FROM public.utilisateurs
     WHERE id = $1
     LIMIT 1`,
    [req.params.id],
  );
  if (!result.rows[0]) return res.json(null);
  return res.json(result.rows[0]);
});

app.get('/api/categories', async (_req, res) => {
  const result = await pool.query(
    'SELECT id, nomfr, estactive FROM public.categories WHERE estactive = true ORDER BY id ASC',
  );
  return res.json(result.rows);
});

app.get('/api/wilayas', async (_req, res) => {
  const result = await pool.query(
    'SELECT id, code, nomfr FROM public.wilayas ORDER BY code ASC',
  );
  return res.json(result.rows);
});

app.get('/api/wilayas/:id/communes', async (req, res) => {
  const wilayaId = numberParam(req.params.id, null, 1, 1000);
  const result = await pool.query(
    'SELECT id, wilayaid, nomfr FROM public.communes WHERE wilayaid = $1 ORDER BY nomfr ASC',
    [wilayaId],
  );
  return res.json(result.rows);
});

app.get('/api/services', optionalAuth, async (req, res) => {
  const limit = numberParam(req.query.limit, 50, 1, 100);
  const offset = numberParam(req.query.offset, 0, 0, 10_000_000);
  const filters = [];
  const values = [];
  if (req.auth?.userId) {
    values.push(req.auth.userId);
    filters.push(`s.utilisateurid <> $${values.length}`);
  }
  const addFilter = (sql, value) => {
    values.push(value);
    filters.push(sql.replace('?', `$${values.length}`));
  };

  if (typeof req.query.type === 'string' && req.query.type) {
    addFilter('s.type = ?', req.query.type);
  }
  if (req.query.categorieId != null) {
    addFilter(
      's.categorieid = ?',
      numberParam(req.query.categorieId, null, 1, 100_000),
    );
  }
  if (req.query.wilayaId != null) {
    addFilter(
      's.wilayaid = ?',
      numberParam(req.query.wilayaId, null, 1, 1000),
    );
  }
  if (typeof req.query.search === 'string' && req.query.search.trim()) {
    const search = `%${req.query.search.trim()}%`;
    values.push(search);
    const index = values.length;
    filters.push(`(s.titre ILIKE $${index} OR s.description ILIKE $${index})`);
  }
  values.push(limit, offset);
  const limitIndex = values.length - 1;
  const offsetIndex = values.length;
  const result = await pool.query(
    `SELECT s.id, s.categorieid, s.titre, s.description, s.type,
            s.prixmin, s.prixmax, s.prixfinal, s.wilayaid, s.communeid,
            s.utilisateurid, s.creele,
            c.nomfr AS categorienom, w.nomfr AS wilayanom,
            cm.nomfr AS communenom, u.nom AS utilisateurnom,
            u.prenom AS utilisateurprenom,
            u.numerotelephone AS utilisateurtel
     FROM public.services s
     LEFT JOIN public.categories c ON s.categorieid = c.id
     LEFT JOIN public.wilayas w ON s.wilayaid = w.id
     LEFT JOIN public.communes cm ON s.communeid = cm.id
     LEFT JOIN public.utilisateurs u ON s.utilisateurid = u.id
     ${filters.length ? `WHERE ${filters.join(' AND ')}` : ''}
     ORDER BY s.creele DESC
     LIMIT $${limitIndex} OFFSET $${offsetIndex}`,
    values,
  );
  return res.json(result.rows);
});

app.post('/api/services', requireAuth, async (req, res) => {
  const utilisateurId = req.auth.userId;
  const categorieId = numberParam(req.body.categorieId, null, 1, 100_000);
  const wilayaId = numberParam(req.body.wilayaId, null, 1, 1000);
  const communeId = req.body.communeId == null
    ? null
    : numberParam(req.body.communeId, null, 1, 100_000);
  const titre = requiredString(req.body.titre, 'Title', 200);
  const description = requiredString(req.body.description, 'Description');
  const type = req.body.type === 'demande' ? 'demande' : 'service';
  const prixMin = Number(req.body.prixMin);
  const prixMax = req.body.prixMax == null ? null : Number(req.body.prixMax);
  if (!Number.isFinite(prixMin) || prixMin < 0 ||
      (prixMax != null && (!Number.isFinite(prixMax) || prixMax < prixMin))) {
    throw new ApiError(400, 'Enter a valid price range.');
  }

  const result = await pool.query(
    `INSERT INTO public.services
       (utilisateurid, categorieid, wilayaid, communeid, titre, description,
        type, prixmin, prixmax)
     VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
     RETURNING id, categorieid, titre, description, type, prixmin, prixmax,
               prixfinal, wilayaid, communeid, utilisateurid, creele`,
    [
      utilisateurId,
      categorieId,
      wilayaId,
      communeId,
      titre,
      description,
      type,
      prixMin,
      prixMax,
    ],
  );
  return res.status(201).json(result.rows[0]);
});

app.get('/api/services/:id/photos', async (req, res) => {
  const result = await pool.query(
    'SELECT * FROM public.photos_service WHERE serviceid = $1 ORDER BY position ASC',
    [req.params.id],
  );
  return res.json(result.rows);
});

async function ensureConversationWithInitialMessage(
  client,
  demandeId,
  demandeurId,
  message,
) {
  const inserted = await client.query(
    `INSERT INTO public.conversations (demandeid)
     SELECT $1
     WHERE NOT EXISTS (
       SELECT 1 FROM public.conversations WHERE demandeid = $1
     )
     RETURNING id`,
    [demandeId],
  );
  const existing = inserted.rows[0]
    ? null
    : await client.query(
      'SELECT id FROM public.conversations WHERE demandeid = $1 LIMIT 1',
      [demandeId],
    );
  const conversationId = inserted.rows[0]?.id ?? existing?.rows[0]?.id;
  if (conversationId == null) {
    throw new Error('Could not create or find the conversation for this request.');
  }

  await client.query(
    `INSERT INTO public.messages (conversationid, expediteurid, contenu)
     SELECT $1, $2, $3
     WHERE NOT EXISTS (
       SELECT 1 FROM public.messages WHERE conversationid = $1
     )`,
    [conversationId, demandeurId, message],
  );
  return conversationId;
}

app.get('/api/demandes', requireAuth, async (req, res) => {
  const userId = req.auth.userId;
  const result = await pool.query(
    `SELECT d.id, d.serviceid, d.demandeurid, d.prestataireid, d.message,
            d.datesouhaitee, d.statut, d.creele, d.repondule,
            s.titre AS servicetitre, s.prixmin AS serviceprixmin,
            u.nom AS demandeurnom,
            u.prenom AS demandeurprenom, p.nom AS prestatairenom,
            p.prenom AS prestataireprenom, m.id AS missionid,
            m.statut AS missionstatut
     FROM public.demandes_service d
     JOIN public.services s ON d.serviceid = s.id
     JOIN public.utilisateurs u ON d.demandeurid = u.id
     JOIN public.utilisateurs p ON d.prestataireid = p.id
     LEFT JOIN public.missions m ON m.demandeid = d.id
     WHERE d.demandeurid = $1 OR d.prestataireid = $1
     ORDER BY d.creele DESC`,
    [userId],
  );
  return res.json(result.rows);
});

app.post('/api/demandes', requireAuth, async (req, res) => {
  const serviceId = requiredString(req.body.serviceId, 'Service ID', 100);
  const demandeurId = req.auth.userId;
  const prestataireId = requiredString(req.body.prestataireId, 'Provider ID', 100);
  const message = requiredString(req.body.message, 'Message');
  const dateSouhaitee = optionalDate(req.body.dateSouhaitee);
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const service = await client.query(
      'SELECT utilisateurid, titre FROM public.services WHERE id = $1 LIMIT 1',
      [serviceId],
    );
    if (service.rows[0]?.utilisateurid === demandeurId) {
      throw new ApiError(403, 'You cannot respond to your own listing.');
    }
    if (!service.rows[0] || service.rows[0].utilisateurid !== prestataireId) {
      throw new ApiError(400, 'The selected provider does not own this service.');
    }
    const result = await client.query(
      `INSERT INTO public.demandes_service
         (serviceid, demandeurid, prestataireid, message, datesouhaitee, statut)
       VALUES ($1, $2, $3, $4, $5::date, 'en_attente')
       RETURNING id, serviceid, demandeurid, prestataireid, message,
                 datesouhaitee, statut, creele, repondule`,
      [serviceId, demandeurId, prestataireId, message, dateSouhaitee],
    );
    await ensureConversationWithInitialMessage(
      client,
      result.rows[0].id,
      demandeurId,
      message,
    );
    await scheduleRequestReminder(client, result.rows[0].id);
    await enqueueNotification(client, {
      recipientId: prestataireId,
      serviceId,
      type: 'nouvelle_demande',
      title: 'Nouvelle demande reçue',
      body: `Vous avez reçu une nouvelle demande pour « ${service.rows[0].titre} ».`,
    });
    await client.query('COMMIT');
    return res.status(201).json(result.rows[0]);
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    client.release();
  }
});

app.patch('/api/demandes/:id/status', requireAuth, async (req, res) => {
  const statut = requiredString(req.body.statut, 'Status', 30);
  if (!['acceptee', 'refusee', 'terminee'].includes(statut)) {
    throw new ApiError(400, 'Invalid request status.');
  }
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const found = await client.query(
      `SELECT d.id, d.prestataireid, d.demandeurid, d.message, d.statut,
              d.serviceid, s.titre AS servicetitre
       FROM public.demandes_service d
       JOIN public.services s ON s.id = d.serviceid
       WHERE d.id = $1
       FOR UPDATE OF d`,
      [req.params.id],
    );
    const demande = found.rows[0];
    if (!demande) throw new ApiError(404, 'Request not found.');
    if (demande.prestataireid !== req.auth.userId) {
      throw new ApiError(403, 'Only the assigned provider can update this request.');
    }
    const validTransition =
      (demande.statut === 'en_attente' &&
        ['acceptee', 'refusee'].includes(statut)) ||
      (demande.statut === 'acceptee' &&
        ['terminee', 'refusee'].includes(statut));
    if (demande.statut !== statut && !validTransition) {
      throw new ApiError(409, 'This request status transition is not allowed.');
    }
    if (demande.statut !== statut) {
      await client.query(
        'UPDATE public.demandes_service SET statut = $1, repondule = NOW() WHERE id = $2',
        [statut, req.params.id],
      );
    }
    if (statut === 'acceptee') {
      await client.query(
        `INSERT INTO public.missions (demandeid, statut)
         VALUES ($1, 'en_cours')
         ON CONFLICT (demandeid) DO NOTHING`,
        [req.params.id],
      );
      await ensureConversationWithInitialMessage(
        client,
        req.params.id,
        demande.demandeurid,
        demande.message,
      );
    }
    if (demande.statut !== statut && statut === 'acceptee') {
      await enqueueNotification(client, {
        recipientId: demande.demandeurid,
        serviceId: demande.serviceid,
        type: 'confirmation',
        title: 'Demande confirmée',
        body: `Votre demande pour « ${demande.servicetitre} » a été acceptée.`,
      });
    } else if (demande.statut !== statut && statut === 'terminee') {
      await enqueueNotification(client, {
        recipientId: demande.demandeurid,
        serviceId: demande.serviceid,
        type: 'termine',
        title: 'Mission terminée',
        body: `La mission « ${demande.servicetitre} » a été marquée comme terminée.`,
      });
    }
    await client.query('COMMIT');
    return res.json({ status: statut });
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    client.release();
  }
});

app.patch('/api/missions/:id/confirm', requireAuth, async (req, res) => {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const found = await client.query(
      `SELECT m.id, m.statut, d.demandeurid, d.prestataireid,
              d.statut AS demandestatut, d.serviceid, s.titre AS servicetitre
       FROM public.missions m
       JOIN public.demandes_service d ON d.id = m.demandeid
       JOIN public.services s ON s.id = d.serviceid
       WHERE m.id = $1
       FOR UPDATE OF m`,
      [req.params.id],
    );
    const mission = found.rows[0];
    if (!mission) throw new ApiError(404, 'Mission not found.');
    if (mission.demandeurid !== req.auth.userId) {
      throw new ApiError(403, 'Only the requester can confirm this mission.');
    }
    if (
      mission.statut === 'confirmee' &&
      mission.demandestatut === 'terminee'
    ) {
      await client.query('COMMIT');
      return res.json({ status: 'confirmee' });
    }
    if (
      mission.statut !== 'en_attente_de_confirmation' ||
      mission.demandestatut !== 'terminee'
    ) {
      throw new ApiError(409, 'The provider has not marked this mission complete.');
    }
    await client.query(
      `UPDATE public.missions
       SET statut = 'confirmee', finconfirmeele = NOW()
       WHERE id = $1`,
      [req.params.id],
    );
    await enqueueNotification(client, {
      recipientId: mission.prestataireid,
      serviceId: mission.serviceid,
      type: 'confirmation',
      title: 'Mission confirmée',
      body: `La mission « ${mission.servicetitre} » a été confirmée comme terminée.`,
    });
    await client.query('COMMIT');
    return res.json({ status: 'confirmee' });
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    client.release();
  }
});

app.post('/api/chat/start', requireAuth, async (req, res) => {
  const serviceId = requiredString(req.body.serviceId, 'Service ID', 100);
  const demandeurId = requiredString(req.body.demandeurId, 'Requester ID', 100);
  const prestataireId = requiredString(req.body.prestataireId, 'Provider ID', 100);
  const message = requiredString(req.body.message, 'Message');
  const dateSouhaitee = optionalDate(req.body.dateSouhaitee);
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const service = await client.query(
      'SELECT utilisateurid, type, titre FROM public.services WHERE id = $1 LIMIT 1',
      [serviceId],
    );
    const ownerId = service.rows[0]?.utilisateurid;
    if (ownerId === req.auth.userId) {
      throw new ApiError(403, 'You cannot respond to your own listing.');
    }
    const requesterMatches = service.rows[0]?.type === 'demande'
      ? demandeurId === ownerId && prestataireId === req.auth.userId
      : demandeurId === req.auth.userId && prestataireId === ownerId;
    if (!service.rows[0] || !requesterMatches) {
      throw new ApiError(403, 'You cannot create a request for this service.');
    }

    const demande = await client.query(
      `INSERT INTO public.demandes_service
         (serviceid, demandeurid, prestataireid, message, datesouhaitee, statut)
       VALUES ($1, $2, $3, $4, $5::date, 'en_attente')
       RETURNING id`,
      [serviceId, demandeurId, prestataireId, message, dateSouhaitee],
    );
    const demandeId = demande.rows[0].id;
    const conversationId = await ensureConversationWithInitialMessage(
      client,
      demandeId,
      req.auth.userId,
      message,
    );
    await scheduleRequestReminder(client, demandeId);
    await enqueueNotification(client, {
      recipientId: ownerId,
      serviceId,
      type: 'nouvelle_demande',
      title: 'Nouvelle demande reçue',
      body: `Vous avez reçu une nouvelle demande pour « ${service.rows[0].titre} ».`,
    });
    const result = await client.query(
      `SELECT c.id, c.demandeid, c.creele, d.serviceid,
              d.demandeurid, d.prestataireid,
              u1.nom AS demandeurnom, u1.prenom AS demandeurprenom,
              u2.nom AS prestatairenom, u2.prenom AS prestataireprenom,
              $2::text AS derniermessage
       FROM public.conversations c
       JOIN public.demandes_service d ON c.demandeid = d.id
       JOIN public.utilisateurs u1 ON d.demandeurid = u1.id
       JOIN public.utilisateurs u2 ON d.prestataireid = u2.id
       WHERE c.id = $1`,
      [conversationId, message],
    );
    await client.query('COMMIT');
    return res.status(201).json(result.rows[0]);
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    client.release();
  }
});

app.get('/api/conversations', requireAuth, async (req, res) => {
  const limit = numberParam(req.query.limit, 50, 1, 100);
  const offset = numberParam(req.query.offset, 0, 0, 10_000_000);
  const result = await pool.query(
    `SELECT c.id, c.demandeid, c.creele, d.serviceid,
            d.demandeurid, d.prestataireid,
            u1.nom AS demandeurnom, u1.prenom AS demandeurprenom,
            u2.nom AS prestatairenom, u2.prenom AS prestataireprenom,
            (SELECT contenu FROM public.messages m
             WHERE m.conversationid = c.id
             ORDER BY m.envoyele DESC LIMIT 1) AS derniermessage,
            (SELECT envoyele FROM public.messages m
             WHERE m.conversationid = c.id
             ORDER BY m.envoyele DESC LIMIT 1) AS dernierenvois
     FROM public.conversations c
     JOIN public.demandes_service d ON c.demandeid = d.id
     JOIN public.utilisateurs u1 ON d.demandeurid = u1.id
     JOIN public.utilisateurs u2 ON d.prestataireid = u2.id
     WHERE d.demandeurid = $1 OR d.prestataireid = $1
     ORDER BY c.creele DESC
     LIMIT $2 OFFSET $3`,
    [req.auth.userId, limit, offset],
  );
  return res.json(result.rows);
});

async function assertConversationParticipant(queryable, conversationId, userId) {
  const result = await queryable.query(
    `SELECT c.id, d.demandeurid, d.prestataireid, d.serviceid, s.titre
     FROM public.conversations c
     JOIN public.demandes_service d ON c.demandeid = d.id
     JOIN public.services s ON s.id = d.serviceid
     WHERE c.id = $1 AND (d.demandeurid = $2 OR d.prestataireid = $2)
     LIMIT 1`,
    [conversationId, userId],
  );
  if (!result.rows[0]) {
    throw new ApiError(404, 'Conversation not found.');
  }
  return result.rows[0];
}

app.get('/api/conversations/:id/messages', requireAuth, async (req, res) => {
  const limit = numberParam(req.query.limit, 50, 1, 100);
  const offset = numberParam(req.query.offset, 0, 0, 10_000_000);
  await assertConversationParticipant(pool, req.params.id, req.auth.userId);
  const result = await pool.query(
    `SELECT m.id, m.conversationid, m.expediteurid, m.contenu, m.envoyele,
            m.lule, u.nom AS expediteurnom, u.prenom AS expediteurprenom
     FROM public.messages m
     JOIN public.utilisateurs u ON m.expediteurid = u.id
     WHERE m.conversationid = $1
     ORDER BY m.envoyele DESC
     LIMIT $2 OFFSET $3`,
    [req.params.id, limit, offset],
  );
  return res.json(result.rows.reverse());
});

app.post('/api/conversations/:id/messages', requireAuth, async (req, res) => {
  const contenu = requiredString(req.body.contenu, 'Message');
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    const conversation = await assertConversationParticipant(
      client,
      req.params.id,
      req.auth.userId,
    );
    const result = await client.query(
      `INSERT INTO public.messages (conversationid, expediteurid, contenu)
       VALUES ($1, $2, $3)
       RETURNING id, conversationid, expediteurid, contenu, envoyele, lule`,
      [req.params.id, req.auth.userId, contenu],
    );
    const recipientId = req.auth.userId === conversation.demandeurid
      ? conversation.prestataireid
      : conversation.demandeurid;
    await enqueueNotification(client, {
      recipientId,
      serviceId: conversation.serviceid,
      type: 'message',
      title: 'Nouveau message',
      body: `Vous avez reçu un nouveau message concernant « ${conversation.titre} ».`,
    });
    await client.query('COMMIT');
    return res.status(201).json(result.rows[0]);
  } catch (error) {
    await client.query('ROLLBACK').catch(() => {});
    throw error;
  } finally {
    client.release();
  }
});

app.get('/api/providers/:id/avis', async (req, res) => {
  const result = await pool.query(
    `SELECT a.id, a.missionid, a.demandeurid, a.prestataireid, a.note,
            a.commentaire, a.reponseprestataire, a.creele,
            u.nom AS demandeurnom, u.prenom AS demandeurprenom
     FROM public.avis a
     JOIN public.utilisateurs u ON a.demandeurid = u.id
     WHERE a.prestataireid = $1
     ORDER BY a.creele DESC`,
    [req.params.id],
  );
  return res.json(result.rows);
});

app.post('/api/avis', requireAuth, async (req, res) => {
  const missionId = requiredString(req.body.missionId, 'Mission ID', 100);
  const note = numberParam(req.body.note, null, 1, 5);
  const commentaire = requiredString(req.body.commentaire, 'Review');
  const mission = await pool.query(
    `SELECT m.id, m.statut, d.demandeurid, d.prestataireid
     FROM public.missions m
     JOIN public.demandes_service d ON d.id = m.demandeid
     WHERE m.id = $1
     LIMIT 1`,
    [missionId],
  );
  const row = mission.rows[0];
  if (!row) throw new ApiError(404, 'Mission not found.');
  if (row.demandeurid !== req.auth.userId) {
    throw new ApiError(403, 'Only the requester can review this mission.');
  }
  if (row.statut !== 'confirmee') {
    throw new ApiError(409, 'Confirm the completed mission before reviewing it.');
  }
  try {
    const result = await pool.query(
      `INSERT INTO public.avis (missionid, demandeurid, prestataireid, note, commentaire)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING id, missionid, demandeurid, prestataireid, note,
                 commentaire, reponseprestataire, creele`,
      [missionId, req.auth.userId, row.prestataireid, note, commentaire],
    );
    return res.status(201).json(result.rows[0]);
  } catch (error) {
    if (error.code === '23505') {
      throw new ApiError(409, 'A review already exists for this mission.');
    }
    throw error;
  }
});

app.get('/api/notifications', requireAuth, async (req, res) => {
  const limit = numberParam(req.query.limit, 50, 1, 100);
  const offset = numberParam(req.query.offset, 0, 0, 10_000_000);
  const result = await pool.query(
    `SELECT id, utilisateurid, serviceid, type, titre, corps,
            creele AS envoyele, lule
     FROM public.notification_outbox
     WHERE utilisateurid = $1
     ORDER BY creele DESC
     LIMIT $2 OFFSET $3`,
    [req.auth.userId, limit, offset],
  );
  return res.json(result.rows);
});

app.get('/api/notifications/inbox', requireAuth, async (req, res) => {
  const limit = numberParam(req.query.limit, 100, 1, 100);
  const offset = numberParam(req.query.offset, 0, 0, 10_000_000);
  const result = await pool.query(
    `SELECT id, utilisateurid, serviceid, type, titre, corps, creele
     FROM public.notification_outbox
     WHERE utilisateurid = $1 AND synchronisee IS NULL
     ORDER BY creele DESC
     LIMIT $2 OFFSET $3`,
    [req.auth.userId, limit, offset],
  );
  return res.json(result.rows);
});

app.post('/api/notifications/inbox/ack', requireAuth, async (req, res) => {
  const { ids } = req.body;
  const isUuid = (id) =>
    typeof id === 'string' &&
    /^[\da-f]{8}-[\da-f]{4}-[\da-f]{4}-[\da-f]{4}-[\da-f]{12}$/i.test(id);
  if (
    !Array.isArray(ids) ||
    ids.length > 100 ||
    ids.some((id) => !isUuid(id))
  ) {
    throw new ApiError(400, 'Provide up to 100 notification IDs.');
  }
  if (ids.length > 0) {
    await pool.query(
      `UPDATE public.notification_outbox
       SET synchronisee = COALESCE(synchronisee, NOW())
       WHERE utilisateurid = $1 AND id = ANY($2::uuid[])`,
      [req.auth.userId, ids],
    );
  }
  return res.status(204).end();
});

app.patch('/api/notifications/read-all', requireAuth, async (req, res) => {
  await pool.query(
    `UPDATE public.notification_outbox
     SET lule = NOW()
     WHERE utilisateurid = $1 AND lule IS NULL`,
    [req.auth.userId],
  );
  return res.json({ status: 'ok' });
});

app.patch('/api/notifications/:id/read', requireAuth, async (req, res) => {
  const result = await pool.query(
    `UPDATE public.notification_outbox
     SET lule = NOW()
     WHERE id = $1 AND utilisateurid = $2
     RETURNING id`,
    [req.params.id, req.auth.userId],
  );
  if (!result.rows[0]) throw new ApiError(404, 'Notification not found.');
  return res.json({ status: 'ok' });
});

app.delete('/api/notifications/:id', requireAuth, async (req, res) => {
  const result = await pool.query(
    `DELETE FROM public.notification_outbox
     WHERE id = $1 AND utilisateurid = $2
     RETURNING id`,
    [req.params.id, req.auth.userId],
  );
  if (!result.rows[0]) throw new ApiError(404, 'Notification not found.');
  return res.status(204).end();
});

app.get('/api/placements', async (req, res) => {
  const emplacement = typeof req.query.emplacement === 'string'
    ? req.query.emplacement
    : null;
  const result = emplacement == null
    ? await pool.query(
      `SELECT p.*, a.nommarque
       FROM public.placements_publicitaires p
       JOIN public.annonceurs a ON p.annonceurid = a.id`,
    )
    : await pool.query(
      `SELECT p.*, a.nommarque
       FROM public.placements_publicitaires p
       JOIN public.annonceurs a ON p.annonceurid = a.id
       WHERE p.emplacement = $1`,
      [emplacement],
    );
  return res.json(result.rows);
});

app.use((_req, _res, next) => {
  next(new ApiError(404, 'Endpoint not found.'));
});

app.use((error, req, res, _next) => {
  if (error instanceof ApiError) {
    return res.status(error.status).json({ error: error.message });
  }
  console.error('Unhandled API error', {
    method: req.method,
    path: req.path,
    name: error?.name,
    code: error?.code,
    message: error?.message,
  });
  return res.status(500).json({
    error: 'The server could not complete this request. Please try again later.',
  });
});

export default app;
