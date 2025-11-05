# Environment Variables Setup Guide

This project uses environment variables to protect sensitive information like API keys and client IDs. This allows you to share your codebase with potential employers without exposing your credentials.

## 📁 Files Structure

- **`.env`** - Contains your actual sensitive values (DO NOT COMMIT - already in `.gitignore`)
- **`.env.example`** - Template file showing required variables (safe to commit)
- **`lib/firebase_options.dart`** - Now reads from environment variables
- **`lib/services/auth_service.dart`** - Now reads Google Client ID from environment variables
- **`web/index.html`** - Contains placeholder for Google Client ID

## 🔧 Setup Instructions

### 1. Install Dependencies

First, install the `flutter_dotenv` package:

```bash
flutter pub get
```

### 2. Create Your `.env` File

Copy the example file and fill in your values:

```bash
# Copy the example file
cp .env.example .env

# Then edit .env with your actual values
```

Or manually create a `.env` file in the project root with the following structure:

```env
# Firebase Configuration - Web Platform
FIREBASE_WEB_API_KEY=your_web_api_key_here
FIREBASE_WEB_APP_ID=your_web_app_id_here
FIREBASE_WEB_MESSAGING_SENDER_ID=your_messaging_sender_id_here
FIREBASE_WEB_PROJECT_ID=your_project_id_here
FIREBASE_WEB_AUTH_DOMAIN=your_project_id.firebaseapp.com
FIREBASE_WEB_STORAGE_BUCKET=your_project_id.firebasestorage.app
FIREBASE_WEB_MEASUREMENT_ID=your_measurement_id_here

# Firebase Configuration - Android Platform
FIREBASE_ANDROID_API_KEY=your_android_api_key_here
FIREBASE_ANDROID_APP_ID=your_android_app_id_here
FIREBASE_ANDROID_MESSAGING_SENDER_ID=your_messaging_sender_id_here
FIREBASE_ANDROID_PROJECT_ID=your_project_id_here
FIREBASE_ANDROID_AUTH_DOMAIN=your_project_id.firebaseapp.com
FIREBASE_ANDROID_STORAGE_BUCKET=your_project_id.firebasestorage.app

# Firebase Configuration - iOS Platform
FIREBASE_IOS_API_KEY=your_ios_api_key_here
FIREBASE_IOS_APP_ID=your_ios_app_id_here
FIREBASE_IOS_MESSAGING_SENDER_ID=your_messaging_sender_id_here
FIREBASE_IOS_PROJECT_ID=your_project_id_here
FIREBASE_IOS_AUTH_DOMAIN=your_project_id.firebaseapp.com
FIREBASE_IOS_STORAGE_BUCKET=your_project_id.firebasestorage.app
FIREBASE_IOS_BUNDLE_ID=com.example.budgetingApp

# Google Sign-In Configuration
GOOGLE_CLIENT_ID=your_google_client_id_here.apps.googleusercontent.com
```

### 3. Get Your Firebase Values

You can find these values in your Firebase Console:

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Click the gear icon ⚙️ → **Project Settings**
4. Scroll to **Your apps** section
5. For each platform (Web, Android, iOS), you'll find:
   - `apiKey` → `FIREBASE_*_API_KEY`
   - `appId` → `FIREBASE_*_APP_ID`
   - `messagingSenderId` → `FIREBASE_*_MESSAGING_SENDER_ID`
   - `projectId` → `FIREBASE_*_PROJECT_ID`
   - `authDomain` → `FIREBASE_*_AUTH_DOMAIN`
   - `storageBucket` → `FIREBASE_*_STORAGE_BUCKET`

### 4. Get Your Google Client ID

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your Firebase project
3. Navigate to **APIs & Services** → **Credentials**
4. Find your **OAuth 2.0 Client ID** for web
5. Copy the full client ID (ends with `.apps.googleusercontent.com`)

### 5. Update Web Index.html (Optional)

For web builds, you need to replace the placeholder in `web/index.html`:

```html
<!-- Replace this line: -->
<meta name="google-signin-client_id" content="GOOGLE_CLIENT_ID_PLACEHOLDER">

<!-- With your actual client ID: -->
<meta name="google-signin-client_id" content="your-actual-client-id.apps.googleusercontent.com">
```

**Note:** For portfolio/showcase purposes, you can leave the placeholder. The app won't work for Google Sign-In on web without the actual client ID, but all other functionality will work.

## 🚀 Running the App

Once your `.env` file is set up:

```bash
# Run on mobile
flutter run

# Run on web
flutter run -d chrome
```

## 📝 For Portfolio/Showcase

When sharing your code with potential employers:

1. ✅ **Commit** `.env.example` (safe template)
2. ❌ **Don't commit** `.env` (already in `.gitignore`)
3. ✅ All code files are safe - they reference environment variables, not hardcoded values
4. ✅ The `web/index.html` has a placeholder - safe to share

## 🔒 Security Notes

- Never commit your `.env` file to version control
- The `.env` file is already in `.gitignore`
- If you accidentally commit sensitive data, use `git rm --cached .env` to remove it
- Consider rotating your API keys if they were ever exposed

## 🛠️ Troubleshooting

### Error: "Unable to load asset: .env"

**Solution:** Make sure `.env` file exists in the project root (same level as `pubspec.yaml`)

### Error: "Undefined name 'FIREBASE_WEB_API_KEY'"

**Solution:** Make sure all required environment variables are set in your `.env` file. Check `.env.example` for the complete list.

### Web Google Sign-In not working

**Solution:** Make sure you've replaced `GOOGLE_CLIENT_ID_PLACEHOLDER` in `web/index.html` with your actual client ID.

## 📚 Additional Resources

- [flutter_dotenv Documentation](https://pub.dev/packages/flutter_dotenv)
- [Firebase Console](https://console.firebase.google.com/)
- [Google Cloud Console](https://console.cloud.google.com/)

