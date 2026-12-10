import 'dotenv/config';
import bcrypt from 'bcryptjs';
import { pool } from '../src/db.js';

const client = await pool.connect();
try {
  await client.query('BEGIN');
  const result = await client.query(
    `SELECT id, empreintemotdepasse
     FROM public.utilisateurs
     WHERE empreintemotdepasse IS NOT NULL
       AND empreintemotdepasse NOT LIKE $1
     FOR UPDATE`,
    ['$2%'],
  );

  for (const row of result.rows) {
    const hash = await bcrypt.hash(row.empreintemotdepasse, 12);
    await client.query(
      'UPDATE public.utilisateurs SET empreintemotdepasse = $1 WHERE id = $2',
      [hash, row.id],
    );
  }

  await client.query('COMMIT');
  console.log(`Migrated ${result.rowCount} legacy password value(s) to bcrypt.`);
} catch (error) {
  await client.query('ROLLBACK').catch(() => {});
  console.error('Password migration failed; no migration changes were committed.');
  process.exitCode = 1;
} finally {
  client.release();
  await pool.end();
}
