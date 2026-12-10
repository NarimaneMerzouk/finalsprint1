# MoulèTask API

The Flutter app calls this API over HTTPS. PostgreSQL credentials, password
hashing, and database queries stay on the server.

## Local run

Requirements: Node.js 22 or newer and access to the Neon PostgreSQL database.

1. Copy `.env.example` to `.env`.
2. Fill in `DATABASE_URL` from Neon and set a random `JWT_SECRET` of at least
   32 characters. Keep `.env` private; it is ignored by Git.
3. To enable push delivery, create a Firebase service account for the same
   Firebase project used by the app. Set `FIREBASE_SERVICE_ACCOUNT_JSON` to the
   complete service-account JSON on the API server only. For a `.env` file,
   keep it on one line and escape newlines in `private_key` as `\n`. Never add
   this credential to Flutter, the web service worker, or source control.
4. Install and start the API:

   ```powershell
   npm install
   npm run dev
   ```

5. Open `http://localhost:3000/health`. A successful response is
   `{"status":"ok"}`.
6. In another terminal, run Flutter with the API URL:

   ```powershell
   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api
   ```

Registration and sign-in return an access token immediately after the account
details are accepted.

For Android Emulator, use `http://10.0.2.2:3000/api`. For a physical phone, use
the development computer's LAN IP and ensure the phone can reach port 3000.
The API registers each signed-in device's FCM token and sends push notifications
for new requests, messages, request acceptance, and mission completion. For an
accepted request with a requested service date, both participants receive a
reminder at 09:00 Algeria time on the preceding day. The API creates its
`notification_outbox` and `notification_reminders` tables and widens the
existing `jetons_appareil.jetonfcm` column on startup; the database role needs
permission to create those tables and alter that column.
The API process must remain running for the 15-second delivery poll and
scheduled reminders to run on time. On app launch or notification refresh, the
authenticated inbox is synced into the existing local notification store as a
fallback for pushes received while the app was closed.

On Android, received notifications are saved to the existing SQLite database
and shown on the Notifications screen. The web app keeps its existing
browser-local notification storage. Configure Firebase Web values and the
service worker as described in the root `README.txt`; the same Firebase project
must be used by the API service account.

## Existing password data

The old Flutter client wrote password values directly to the database. Back up
the database first, then run this one-time migration against the existing
records before deploying the new authentication API:

```powershell
npm run migrate:legacy-passwords
```

It hashes legacy values with bcrypt on the server and prints only the number of
updated records. Run it from the `api` directory with a valid local `.env`.
New registrations are bcrypt-hashed by the API before insertion.

## Deploy on Render

1. **Rotate the existing Neon database password first.** It was previously
   included in the Flutter client source, so do not reuse it. If possible,
   create a dedicated database role with only the table permissions required by
   the API.
2. Back up the database, then run the legacy password migration above using
   the rotated credentials.
3. In Render, create a **Web Service** connected to this repository:
   - Root Directory: `api`
   - Runtime: Node
   - Build Command: `npm ci`
   - Start Command: `npm start`
4. Add these environment variables in Render's service settings. Do not put
   values in source files or commit them:
   - `NODE_ENV` = `production`
   - `DATABASE_URL` = Neon PostgreSQL connection string (use the pooler URL)
   - `JWT_SECRET` = a new random secret, at least 32 characters
   - `FIREBASE_SERVICE_ACCOUNT_JSON` = the full Firebase service-account JSON
   - `CORS_ORIGINS` = comma-separated, exact origin(s) of the deployed Flutter
     web app, such as `https://your-app.example`
5. Wait for Render's deploy to finish and check
   `https://YOUR-SERVICE.onrender.com/health`.
6. Configure Flutter with the public API URL:

   ```powershell
   flutter run -d chrome --dart-define=API_BASE_URL=https://YOUR-SERVICE.onrender.com/api
   ```

   For a release web build:

   ```powershell
   flutter build web --release --dart-define=API_BASE_URL=https://YOUR-SERVICE.onrender.com/api
   ```

`API_BASE_URL` can be the service root or include `/api`; the client handles
both. The Flutter client defaults to the deployed service URL above, so no
terminal define is needed for normal runs. To override it for development or
another deployment, pass `--dart-define=API_BASE_URL=...`. This is public
configuration, not a secret. The database URL and JWT signing secret belong
only in Render's environment settings. The API has
allow-listed CORS origins, rate-limited authentication, short-lived signed
tokens, server-side authorization checks, and sanitized database errors.

## Routes

The API exposes the app's current account, category/location, service, request,
conversation/message, review, notification, photo, and placement operations.
Protected data routes require the bearer token returned by login or
registration. `GET /health` checks both the API process and database connection.
