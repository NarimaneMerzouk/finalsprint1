import assert from 'node:assert/strict';
import { once } from 'node:events';
import { after, before, test } from 'node:test';

process.env.DATABASE_URL = 'postgresql://test:test@127.0.0.1:1/test';
process.env.JWT_SECRET = 'test-secret-with-more-than-thirty-two-characters';

const [{ default: app }, { pool }] = await Promise.all([
  import('../src/app.js'),
  import('../src/db.js'),
]);
const { createAccessToken } = await import('../src/auth.js');
const bcrypt = (await import('bcryptjs')).default;
let server;
let baseUrl;

before(async () => {
  server = app.listen(0, '127.0.0.1');
  await once(server, 'listening');
  baseUrl = `http://127.0.0.1:${server.address().port}`;
});

after(async () => {
  await new Promise((resolve, reject) => {
    server.close((error) => error ? reject(error) : resolve());
  });
  await pool.end();
});

async function withDatabaseClient(client, run) {
  const originalConnect = pool.connect;
  pool.connect = async () => client;
  try {
    await run();
  } finally {
    pool.connect = originalConnect;
  }
}

async function withDatabaseQuery(query, run) {
  const originalQuery = pool.query;
  pool.query = query;
  try {
    await run();
  } finally {
    pool.query = originalQuery;
  }
}

test('protected API routes reject unauthenticated callers', async () => {
  const cases = [
    { path: '/api/demandes', method: 'GET' },
    { path: '/api/demandes', method: 'POST' },
    { path: '/api/demandes/test-id/status', method: 'PATCH' },
    { path: '/api/conversations', method: 'GET' },
    { path: '/api/chat/start', method: 'POST' },
    { path: '/api/conversations/test-id/messages', method: 'GET' },
    { path: '/api/conversations/test-id/messages', method: 'POST' },
    { path: '/api/users/me', method: 'PATCH' },
    { path: '/api/missions/test-id/confirm', method: 'PATCH' },
    { path: '/api/devices/fcm-token', method: 'POST' },
    { path: '/api/devices/fcm-token', method: 'DELETE' },
    { path: '/api/notifications/inbox', method: 'GET' },
    { path: '/api/notifications/inbox/ack', method: 'POST' },
    { path: '/api/notifications', method: 'GET' },
    { path: '/api/notifications/read-all', method: 'PATCH' },
    { path: '/api/notifications/test-id/read', method: 'PATCH' },
    { path: '/api/notifications/test-id', method: 'DELETE' },
  ];
  for (const route of cases) {
    const response = await fetch(`${baseUrl}${route.path}`, {
      method: route.method,
    });
    assert.equal(response.status, 401, route.path);
    assert.deepEqual(await response.json(), {
      error: 'Please sign in to continue.',
    });
  }
});

test('unknown routes return a friendly JSON error', async () => {
  const response = await fetch(`${baseUrl}/not-an-api-route`);
  assert.equal(response.status, 404);
  assert.deepEqual(await response.json(), { error: 'Endpoint not found.' });
});

test('creating a request persists its conversation and initial message atomically', async () => {
  const statements = [];
  const client = {
    async query(sql, params = []) {
      const statement = sql.replace(/\s+/g, ' ').trim();
      statements.push({ statement, params });
      if (statement.startsWith('SELECT utilisateurid, titre FROM public.services')) {
        return {
          rows: [{ utilisateurid: 'provider-id', titre: 'Plumbing' }],
        };
      }
      if (statement.startsWith('INSERT INTO public.demandes_service')) {
        return {
          rows: [{
            id: 'demand-id',
            serviceid: 'service-id',
            demandeurid: 'requester-id',
            prestataireid: 'provider-id',
            message: 'Please contact me',
            statut: 'en_attente',
          }],
        };
      }
      if (statement.startsWith('INSERT INTO public.conversations')) {
        return { rows: [{ id: 'conversation-id' }] };
      }
      return { rows: [] };
    },
    release() {},
  };

  await withDatabaseClient(client, async () => {
    const response = await fetch(`${baseUrl}/api/demandes`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${createAccessToken('requester-id')}`,
      },
      body: JSON.stringify({
        serviceId: 'service-id',
        prestataireId: 'provider-id',
        message: 'Please contact me',
      }),
    });
    assert.equal(response.status, 201);
  });

  assert.ok(statements.some(({ statement }) => statement === 'BEGIN'));
  assert.ok(statements.some(({ statement }) =>
    statement.startsWith('INSERT INTO public.demandes_service')));
  assert.ok(statements.some(({ statement }) =>
    statement.startsWith('INSERT INTO public.conversations')));
  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.messages') &&
    params[1] === 'requester-id' &&
    params[2] === 'Please contact me'));
  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.notification_outbox') &&
    params[0] === 'provider-id' &&
    params[2] === 'nouvelle_demande'));
  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.notification_reminders') &&
    params[0] === 'demand-id' &&
    statement.includes("INTERVAL '9 hours'") &&
    params[1] === 'Africa/Algiers'));
  assert.ok(statements.some(({ statement }) => statement === 'COMMIT'));
});

test('accepting a request persists the status and seeds its chat message', async () => {
  const statements = [];
  const client = {
    async query(sql, params = []) {
      const statement = sql.replace(/\s+/g, ' ').trim();
      statements.push({ statement, params });
      if (statement.startsWith('SELECT d.id, d.prestataireid')) {
        return {
          rows: [{
            id: 'demand-id',
            prestataireid: 'provider-id',
            demandeurid: 'requester-id',
            message: 'Please contact me',
            statut: 'en_attente',
            serviceid: 'service-id',
            servicetitre: 'Plumbing',
          }],
        };
      }
      if (statement.startsWith('INSERT INTO public.conversations')) {
        return { rows: [{ id: 'conversation-id' }] };
      }
      return { rows: [] };
    },
    release() {},
  };

  await withDatabaseClient(client, async () => {
    const response = await fetch(
      `${baseUrl}/api/demandes/demand-id/status`,
      {
        method: 'PATCH',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${createAccessToken('provider-id')}`,
        },
        body: JSON.stringify({ statut: 'acceptee' }),
      },
    );
    assert.equal(response.status, 200);
  });

  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('UPDATE public.demandes_service') &&
    params[0] === 'acceptee'));
  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.missions') &&
    statement.includes("'en_cours'") &&
    params[0] === 'demand-id'));
  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.messages') &&
    params[1] === 'requester-id' &&
    params[2] === 'Please contact me'));
  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.notification_outbox') &&
    params[0] === 'requester-id' &&
    params[2] === 'confirmation'));
  assert.ok(statements.some(({ statement }) => statement === 'COMMIT'));
});

test('marking a request complete queues a notification for the requester', async () => {
  const statements = [];
  const client = {
    async query(sql, params = []) {
      const statement = sql.replace(/\s+/g, ' ').trim();
      statements.push({ statement, params });
      if (statement.startsWith('SELECT d.id, d.prestataireid')) {
        return {
          rows: [{
            id: 'demand-id',
            prestataireid: 'provider-id',
            demandeurid: 'requester-id',
            message: 'Please contact me',
            statut: 'acceptee',
            serviceid: 'service-id',
            servicetitre: 'Plumbing',
          }],
        };
      }
      return { rows: [] };
    },
    release() {},
  };

  await withDatabaseClient(client, async () => {
    const response = await fetch(
      `${baseUrl}/api/demandes/demand-id/status`,
      {
        method: 'PATCH',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${createAccessToken('provider-id')}`,
        },
        body: JSON.stringify({ statut: 'terminee' }),
      },
    );
    assert.equal(response.status, 200);
  });

  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.notification_outbox') &&
    params[0] === 'requester-id' &&
    params[2] === 'termine'));
});

test('refusing an in-progress request removes it from active status', async () => {
  const statements = [];
  const client = {
    async query(sql, params = []) {
      const statement = sql.replace(/\s+/g, ' ').trim();
      statements.push({ statement, params });
      if (statement.startsWith('SELECT d.id, d.prestataireid')) {
        return {
          rows: [{
            id: 'demand-id',
            prestataireid: 'provider-id',
            demandeurid: 'requester-id',
            message: 'Please contact me',
            statut: 'acceptee',
            serviceid: 'service-id',
            servicetitre: 'Plumbing',
          }],
        };
      }
      return { rows: [] };
    },
    release() {},
  };

  await withDatabaseClient(client, async () => {
    const response = await fetch(
      `${baseUrl}/api/demandes/demand-id/status`,
      {
        method: 'PATCH',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${createAccessToken('provider-id')}`,
        },
        body: JSON.stringify({ statut: 'refusee' }),
      },
    );
    assert.equal(response.status, 200);
  });

  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('UPDATE public.demandes_service') &&
    params[0] === 'refusee'));
});

test('confirming a completed mission queues a notification for the provider', async () => {
  const statements = [];
  const client = {
    async query(sql, params = []) {
      const statement = sql.replace(/\s+/g, ' ').trim();
      statements.push({ statement, params });
      if (statement.startsWith('SELECT m.id, m.statut')) {
        return {
          rows: [{
            id: 'mission-id',
            statut: 'en_attente_de_confirmation',
            demandeurid: 'requester-id',
            prestataireid: 'provider-id',
            demandestatut: 'terminee',
            serviceid: 'service-id',
            servicetitre: 'Plumbing',
          }],
        };
      }
      return { rows: [] };
    },
    release() {},
  };

  await withDatabaseClient(client, async () => {
    const response = await fetch(
      `${baseUrl}/api/missions/mission-id/confirm`,
      {
        method: 'PATCH',
        headers: {
          Authorization: `Bearer ${createAccessToken('requester-id')}`,
        },
      },
    );
    assert.equal(response.status, 200);
  });

  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.notification_outbox') &&
    params[0] === 'provider-id' &&
    params[2] === 'confirmation'));
});

test('starting a chat persists its request, conversation, and first message', async () => {
  const statements = [];
  const client = {
    async query(sql, params = []) {
      const statement = sql.replace(/\s+/g, ' ').trim();
      statements.push({ statement, params });
      if (statement.startsWith('SELECT utilisateurid, type, titre FROM public.services')) {
        return {
          rows: [{
            utilisateurid: 'provider-id',
            type: 'service',
            titre: 'Plumbing',
          }],
        };
      }
      if (statement.startsWith('INSERT INTO public.demandes_service')) {
        return { rows: [{ id: 'demand-id' }] };
      }
      if (statement.startsWith('INSERT INTO public.conversations')) {
        return { rows: [{ id: 'conversation-id' }] };
      }
      if (statement.startsWith('SELECT c.id, c.demandeid')) {
        return {
          rows: [{
            id: 'conversation-id',
            demandeid: 'demand-id',
            derniermessage: 'Please contact me',
          }],
        };
      }
      return { rows: [] };
    },
    release() {},
  };

  await withDatabaseClient(client, async () => {
    const response = await fetch(`${baseUrl}/api/chat/start`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${createAccessToken('requester-id')}`,
      },
      body: JSON.stringify({
        serviceId: 'service-id',
        demandeurId: 'requester-id',
        prestataireId: 'provider-id',
        message: 'Please contact me',
      }),
    });
    assert.equal(response.status, 201);
  });

  assert.ok(statements.some(({ statement }) =>
    statement.startsWith('INSERT INTO public.demandes_service')));
  assert.ok(statements.some(({ statement }) =>
    statement.startsWith('INSERT INTO public.conversations')));
  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.messages') &&
    params[1] === 'requester-id' &&
    params[2] === 'Please contact me'));
  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.notification_outbox') &&
    params[0] === 'provider-id' &&
    params[2] === 'nouvelle_demande'));
  assert.ok(statements.some(({ statement }) =>
    statement.startsWith('INSERT INTO public.notification_reminders')));
  assert.ok(statements.some(({ statement }) => statement === 'COMMIT'));
});

test('sending a chat message persists it for a conversation participant', async () => {
  const statements = [];
  const client = {
    async query(sql, params = []) {
      const statement = sql.replace(/\s+/g, ' ').trim();
      statements.push({ statement, params });
      if (statement.startsWith('SELECT c.id, d.demandeurid')) {
        return {
          rows: [{
            id: 'conversation-id',
            demandeurid: 'requester-id',
            prestataireid: 'provider-id',
            serviceid: 'service-id',
            titre: 'Plumbing',
          }],
        };
      }
      if (statement.startsWith('INSERT INTO public.messages')) {
        return {
          rows: [{
            id: 'message-id',
            conversationid: 'conversation-id',
            expediteurid: 'requester-id',
            contenu: 'Another message',
            envoyele: '2026-12-09T12:00:00.000Z',
          }],
        };
      }
      return { rows: [] };
    },
    release() {},
  };

  await withDatabaseClient(client, async () => {
    const response = await fetch(
      `${baseUrl}/api/conversations/conversation-id/messages`,
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${createAccessToken('requester-id')}`,
        },
        body: JSON.stringify({ contenu: 'Another message' }),
      },
    );
    assert.equal(response.status, 201);
    assert.equal((await response.json()).id, 'message-id');
  });

  test('registering an FCM token associates it with the authenticated user', async () => {
    const statements = [];
    const client = {
      async query(sql, params = []) {
        statements.push({
          statement: sql.replace(/\s+/g, ' ').trim(),
          params,
        });
        return { rows: [] };
      },
      release() {},
    };

    await withDatabaseClient(client, async () => {
      const response = await fetch(`${baseUrl}/api/devices/fcm-token`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${createAccessToken('recipient-id')}`,
        },
        body: JSON.stringify({ token: 'fcm-device-token' }),
      });
      assert.equal(response.status, 204);
    });

    assert.ok(statements.some(({ statement, params }) =>
      statement.startsWith('DELETE FROM public.jetons_appareil') &&
      params[0] === 'fcm-device-token'));
    assert.ok(statements.some(({ statement, params }) =>
      statement.startsWith('INSERT INTO public.jetons_appareil') &&
      params[0] === 'recipient-id' &&
      params[1] === 'fcm-device-token'));
  });

  test('notification inbox only returns outbox events for the signed-in user', async () => {
    const statements = [];
    await withDatabaseQuery(async (sql, params = []) => {
      statements.push({
        statement: sql.replace(/\s+/g, ' ').trim(),
        params,
      });
      return {
        rows: [{
          id: 'event-id',
          utilisateurid: 'recipient-id',
          type: 'message',
          titre: 'Nouveau message',
          corps: 'Vous avez reçu un nouveau message.',
        }],
      };
    }, async () => {
      const response = await fetch(`${baseUrl}/api/notifications/inbox`, {
        headers: {
          Authorization: `Bearer ${createAccessToken('recipient-id')}`,
        },
      });
      assert.equal(response.status, 200);
      assert.equal((await response.json())[0].id, 'event-id');
    });

    assert.ok(statements.some(({ statement, params }) =>
      statement.includes('FROM public.notification_outbox') &&
      statement.includes('WHERE utilisateurid = $1 AND synchronisee IS NULL') &&
      params[0] === 'recipient-id'));
  });

  test('notification history returns full outbox records for the signed-in user', async () => {
    let captured;
    await withDatabaseQuery(async (sql, params = []) => {
      captured = {
        statement: sql.replace(/\s+/g, ' ').trim(),
        params,
      };
      return {
        rows: [{
          id: 'event-id',
          utilisateurid: 'recipient-id',
          serviceid: 'service-id',
          type: 'message',
          titre: 'Nouveau message',
          corps: 'Vous avez reçu un nouveau message.',
          envoyele: '2026-12-10T12:00:00.000Z',
          lule: null,
        }],
      };
    }, async () => {
      const response = await fetch(`${baseUrl}/api/notifications`, {
        headers: {
          Authorization: `Bearer ${createAccessToken('recipient-id')}`,
        },
      });
      assert.equal(response.status, 200);
      const [notification] = await response.json();
      assert.equal(notification.titre, 'Nouveau message');
      assert.equal(notification.corps, 'Vous avez reçu un nouveau message.');
      assert.equal(notification.lule, null);
    });

    assert.ok(captured.statement.includes('FROM public.notification_outbox'));
    assert.ok(captured.statement.includes('WHERE utilisateurid = $1'));
    assert.deepEqual(captured.params, ['recipient-id', 50, 0]);
  });

  test('marking a notification read updates the external record for its owner', async () => {
    let captured;
    await withDatabaseQuery(async (sql, params = []) => {
      captured = {
        statement: sql.replace(/\s+/g, ' ').trim(),
        params,
      };
      return { rows: [{ id: 'event-id' }] };
    }, async () => {
      const response = await fetch(
        `${baseUrl}/api/notifications/event-id/read`,
        {
          method: 'PATCH',
          headers: {
            Authorization: `Bearer ${createAccessToken('recipient-id')}`,
          },
        },
      );
      assert.equal(response.status, 200);
    });

    assert.ok(captured.statement.startsWith('UPDATE public.notification_outbox'));
    assert.ok(captured.statement.includes('WHERE id = $1 AND utilisateurid = $2'));
    assert.deepEqual(captured.params, ['event-id', 'recipient-id']);
  });

  test('marking all notifications read updates the external inbox', async () => {
    let captured;
    await withDatabaseQuery(async (sql, params = []) => {
      captured = {
        statement: sql.replace(/\s+/g, ' ').trim(),
        params,
      };
      return { rows: [] };
    }, async () => {
      const response = await fetch(
        `${baseUrl}/api/notifications/read-all`,
        {
          method: 'PATCH',
          headers: {
            Authorization: `Bearer ${createAccessToken('recipient-id')}`,
          },
        },
      );
      assert.equal(response.status, 200);
    });

    assert.ok(captured.statement.startsWith('UPDATE public.notification_outbox'));
    assert.ok(captured.statement.includes('WHERE utilisateurid = $1 AND lule IS NULL'));
    assert.deepEqual(captured.params, ['recipient-id']);
  });

  test('deleting a notification is limited to its owner', async () => {
    let captured;
    await withDatabaseQuery(async (sql, params = []) => {
      captured = {
        statement: sql.replace(/\s+/g, ' ').trim(),
        params,
      };
      return { rows: [{ id: 'event-id' }] };
    }, async () => {
      const response = await fetch(
        `${baseUrl}/api/notifications/event-id`,
        {
          method: 'DELETE',
          headers: {
            Authorization: `Bearer ${createAccessToken('recipient-id')}`,
          },
        },
      );
      assert.equal(response.status, 204);
    });

    assert.ok(captured.statement.startsWith('DELETE FROM public.notification_outbox'));
    assert.ok(captured.statement.includes('WHERE id = $1 AND utilisateurid = $2'));
    assert.deepEqual(captured.params, ['event-id', 'recipient-id']);
  });

  test('notification inbox acknowledgements are restricted to the signed-in user', async () => {
    let captured;
    await withDatabaseQuery(async (sql, params = []) => {
      captured = {
        statement: sql.replace(/\s+/g, ' ').trim(),
        params,
      };
      return { rows: [] };
    }, async () => {
      const response = await fetch(
        `${baseUrl}/api/notifications/inbox/ack`,
        {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
            Authorization: `Bearer ${createAccessToken('recipient-id')}`,
          },
          body: JSON.stringify({
            ids: ['7fbe1fa0-75a7-4e8d-a415-6d3ab9a72792'],
          }),
        },
      );
      assert.equal(response.status, 204);
    });

    assert.ok(captured.statement.includes('WHERE utilisateurid = $1'));
    assert.deepEqual(captured.params, [
      'recipient-id',
      ['7fbe1fa0-75a7-4e8d-a415-6d3ab9a72792'],
    ]);
  });

  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.messages') &&
    params[1] === 'requester-id' &&
    params[2] === 'Another message'));
  assert.ok(statements.some(({ statement, params }) =>
    statement.startsWith('INSERT INTO public.notification_outbox') &&
    params[0] === 'provider-id' &&
    params[2] === 'message'));
});

test('registration validates input before accessing the database', async () => {
  const response = await fetch(`${baseUrl}/api/auth/register`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({}),
  });
  assert.equal(response.status, 400);
  assert.deepEqual(await response.json(), { error: 'First name is required.' });
});

test('registration creates an account and token without email verification', async () => {
  const statements = [];
  const client = {
    async query(sql) {
      const statement = sql.replace(/\s+/g, ' ').trim();
      statements.push(statement);
      if (statement.startsWith('INSERT INTO public.utilisateurs')) {
        return {
          rows: [{
            id: 'user-id',
            nom: 'User',
            prenom: 'Test',
            courriel: 'test@example.com',
            numerotelephone: '+213000000000',
            wilayaid: 3,
            communeid: null,
            biographie: null,
            estprestatairefondateur: false,
            creele: new Date(),
          }],
        };
      }
      return { rows: [] };
    },
    release() {},
  };

  await withDatabaseClient(client, async () => {
    const response = await fetch(`${baseUrl}/api/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        prenom: 'Test',
        nom: 'User',
        courriel: 'test@example.com',
        password: 'valid-password',
        numeroTelephone: '+213000000000',
        wilayaId: 3,
      }),
    });
    assert.equal(response.status, 201);
    const payload = await response.json();
    assert.equal(payload.user.id, 'user-id');
    assert.equal(typeof payload.token, 'string');
    assert.equal('verificationRequired' in payload, false);
    assert.ok(statements.includes('COMMIT'));
    assert.ok(!statements.some((statement) =>
      statement.includes('codes_verification_courriel')));
    const insert = statements.find((statement) =>
      statement.startsWith('INSERT INTO public.utilisateurs'));
    assert.match(insert, /'fr', true\)/);
  });
});

test('login returns a session immediately without checking email verification', async () => {
  const passwordHash = await bcrypt.hash('valid-password', 4);
  await withDatabaseQuery(async (statement) => {
    assert.ok(!statement.includes('codes_verification_courriel'));
    return {
      rows: [{
        id: 'user-id',
        nom: 'User',
        prenom: 'Test',
        courriel: 'test@example.com',
        empreintemotdepasse: passwordHash,
        numerotelephone: '+213000000000',
        wilayaid: 3,
        communeid: null,
        biographie: null,
        estprestatairefondateur: false,
        courrielverifie: false,
        creele: new Date(),
      }],
    };
  }, async () => {
    const response = await fetch(`${baseUrl}/api/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        courriel: 'test@example.com',
        password: 'valid-password',
      }),
    });
    assert.equal(response.status, 200);
    const payload = await response.json();
    assert.equal(payload.user.id, 'user-id');
    assert.equal(typeof payload.token, 'string');
    assert.equal('courrielverifie' in payload.user, false);
    assert.equal('verificationRequired' in payload, false);
  });
});

test('email verification endpoints are no longer available', async () => {
  for (const path of [
    '/api/auth/verify-email',
    '/api/auth/verify-login',
    '/api/auth/resend-verification',
    '/api/auth/resend-login-verification',
  ]) {
    const response = await fetch(`${baseUrl}${path}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({}),
    });
    assert.equal(response.status, 404, path);
  }
});
