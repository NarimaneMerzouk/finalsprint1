import assert from 'node:assert/strict';
import { test } from 'node:test';

process.env.DATABASE_URL = 'postgresql://test:test@127.0.0.1:1/test';

const [{ pool }, { processDueReminders }] = await Promise.all([
  import('../src/db.js'),
  import('../src/notifications.js'),
]);

test('scheduled reminders are queued for both participants of an accepted request', async () => {
  const statements = [];
  const client = {
    async query(sql, params = []) {
      const statement = sql.replace(/\s+/g, ' ').trim();
      statements.push({ statement, params });
      if (statement.startsWith('SELECT r.demandeid')) {
        return {
          rows: [{
            demandeid: 'demand-id',
            demandeurid: 'requester-id',
            prestataireid: 'provider-id',
            serviceid: 'service-id',
            statut: 'acceptee',
            datesouhaitee: '2026-12-11',
            servicetitre: 'Plumbing',
          }],
        };
      }
      if (statement.startsWith('SELECT (NOW() AT TIME ZONE')) {
        return { rows: [{ aujourd_hui: '2026-12-10' }] };
      }
      return { rows: [] };
    },
    release() {},
  };
  const originalConnect = pool.connect;
  pool.connect = async () => client;

  try {
    assert.equal(await processDueReminders(), 1);
  } finally {
    pool.connect = originalConnect;
  }

  const reminderRows = statements.filter(({ statement }) =>
    statement.startsWith('INSERT INTO public.notification_outbox'));
  assert.deepEqual(reminderRows.map(({ params }) => params[0]).sort(), [
    'provider-id',
    'requester-id',
  ]);
  assert.ok(reminderRows.every(({ params }) =>
    params[2] === 'rappel' && params[3] === 'Rappel'));
  assert.ok(statements.some(({ statement }) =>
    statement.startsWith('UPDATE public.notification_reminders')));
  assert.ok(statements.some(({ statement }) => statement === 'COMMIT'));
});
