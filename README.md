# Budget Tracker

Cross-platform budgeting app built with Flutter. Supports Google Sign-In and Firebase-backed sync for web and mobile.

## Features
- Google Sign-In
- Cloud sync with Firestore
- Analytics and spending breakdowns
- Light/dark theme support

## Tech Stack
- Flutter, Dart
- Firebase Auth + Firestore
- Provider state management

## Setup
1. Install Flutter (stable channel).
2. Create a Firebase project and enable Google Sign-In + Firestore.
3. Create `.env` from `env.example` and fill in the values.
4. For mobile, add `android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`.

## Run
```bash
flutter pub get
flutter run -d chrome
```

## GitHub Pages
The workflow in `.github/workflows/deploy.yml` builds and deploys on every push to `main`.

Set these repository secrets:
- `FIREBASE_WEB_API_KEY`
- `FIREBASE_WEB_APP_ID`
- `FIREBASE_WEB_AUTH_DOMAIN`
- `FIREBASE_WEB_MESSAGING_SENDER_ID`
- `FIREBASE_WEB_PROJECT_ID`
- `FIREBASE_WEB_STORAGE_BUCKET`
Set this additional secret:
- `GOOGLE_CLIENT_ID`

After the first run, go to Settings -> Pages and select the `gh-pages` branch.

## Notes
- `.env` and Firebase config files are intentionally not committed.
- `web/index.html` uses a client ID placeholder that the workflow replaces at build time.
