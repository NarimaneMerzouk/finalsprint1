# mool_e_task

A new Flutter project.

## Firebase Cloud Messaging

Android uses the Firebase app registered for `com.example.mool_e_task` in
`android/app/google-services.json`. Firebase is initialized before `runApp`;
FCM listeners start with the app and persist received notifications locally.

For Web, register a separate Web app in the same Firebase project. Enable
Firebase Cloud Messaging and create a Web Push certificate key. Configure and
run the app from PowerShell, replacing the example values with the Web app's
Firebase configuration and VAPID key:

```powershell
flutter run -d chrome `
  --dart-define=FIREBASE_WEB_API_KEY=your-api-key `
  --dart-define=FIREBASE_WEB_APP_ID=your-web-app-id `
  --dart-define=FIREBASE_WEB_MESSAGING_SENDER_ID=your-sender-id `
  --dart-define=FIREBASE_WEB_PROJECT_ID=your-project-id `
  --dart-define=FIREBASE_WEB_AUTH_DOMAIN=your-project-id.firebaseapp.com `
  --dart-define=FIREBASE_WEB_STORAGE_BUCKET=your-project-id.firebasestorage.app `
  --dart-define=FIREBASE_WEB_VAPID_KEY=your-web-push-certificate-key
```

Copy the same Web app values into `web/firebase-messaging-sw.js`. Web push
requires HTTPS (localhost is allowed for development), browser notification
permission, and the Firebase Messaging service worker. Web notifications are
stored in browser local storage; Android notifications use the local SQLite
database.
