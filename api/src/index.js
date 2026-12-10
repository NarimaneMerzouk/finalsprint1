import 'dotenv/config';
import app from './app.js';
import { validateAuthConfig } from './auth.js';
import { pool } from './db.js';
import {
  ensureNotificationSchema,
  startNotificationWorker,
} from './notifications.js';

validateAuthConfig();
const port = Number(process.env.PORT ?? 3000);
await ensureNotificationSchema();
const stopNotificationWorker = startNotificationWorker();
const server = app.listen(port, '0.0.0.0', () => {
  console.log(`MoulèTask API listening on port ${port}`);
});

async function shutdown() {
  stopNotificationWorker();
  server.close(async () => {
    await pool.end();
    process.exit(0);
  });
}

process.on('SIGTERM', shutdown);
process.on('SIGINT', shutdown);
