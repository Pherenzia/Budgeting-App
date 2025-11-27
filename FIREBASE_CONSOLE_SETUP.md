# 🔥 Firebase Console Setup Steps

## After Running `flutterfire configure`

### Step 1: Enable Authentication

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **budget-tracker-355bd**
3. Click **Authentication** in the left sidebar
4. Click **Get Started** (if not already enabled)
5. Click the **Sign-in method** tab
6. Enable these providers:

   **Email/Password:**
   - Click on "Email/Password"
   - Toggle **Enable**
   - Click **Save**

   **Google:**
   - Click on "Google"
   - Toggle **Enable**
   - Enter project support email (your email)
   - Click **Save**

### Step 2: Create Firestore Database

1. Click **Firestore Database** in the left sidebar
2. Click **Create database**
3. Choose **Start in test mode** (we'll add security rules later)
4. Select a location (choose closest to your users, e.g., `us-central1`)
5. Click **Enable**

### Step 3: Update Security Rules

Once Firestore is created:

1. Click on the **Rules** tab
2. Replace the rules with this:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own data
    match /users/{userId} {
      allow read: if request.auth != null && request.auth.uid == userId;
      allow write: if request.auth != null && request.auth.uid == userId;
      
      // User transactions
      match /transactions/{transactionId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      
      // User metadata
      match /metadata/{document} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

3. Click **Publish**

### Step 4: (Web Only) Add Authorized Domains

1. Go to **Authentication** → **Settings** tab
2. Scroll to **Authorized domains**
3. Add these domains:
   - `localhost` (already there)
   - Your production domain (when you deploy)

### Step 5: (Web Only) Configure OAuth

For Google Sign-In on Web:

1. Go to **Authentication** → **Sign-in method**
2. Click on **Google** provider
3. Under "Web SDK configuration"
4. Copy your **Web client ID** (you'll need this for advanced config)

---

## 🔍 How to Verify Everything Works

### Check Authentication:
1. Run your app
2. Sign up with email/password or Google
3. Go to Firebase Console → **Authentication** → **Users** tab
4. You should see your user listed

### Check Firestore:
1. Create a transaction in your app
2. Go to Firebase Console → **Firestore Database** → **Data** tab
3. You should see: `users/{your-uid}/transactions/{transaction-id}`

---

## 🚨 Common Issues

### "Firebase options not found"
- Make sure you ran `flutterfire configure`
- Check that `lib/firebase_options.dart` exists

### "Permission denied" in Firestore
- Check your security rules
- Make sure user is authenticated
- Verify the userId matches

### Google Sign-In not working
- iOS: Check GoogleService-Info.plist is added
- Android: Check google-services.json is added
- Web: Check authorized domains

---

## 📱 Platform-Specific Files Created by flutterfire configure

After running the command, these files are created/updated:

- `lib/firebase_options.dart` - Configuration for all platforms
- `android/app/google-services.json` - Android config
- `ios/Runner/GoogleService-Info.plist` - iOS config
- `ios/firebase_app_id_file.json` - iOS app ID

**All these files are auto-generated!** ✨

---

## ✅ Quick Checklist

- [ ] Run `firebase login` ✅
- [ ] Run `flutterfire configure --project=budget-tracker-355bd`
- [ ] Check `lib/firebase_options.dart` was created
- [ ] Enable Authentication (Email + Google)
- [ ] Create Firestore Database
- [ ] Update Firestore Security Rules
- [ ] Run `flutter pub get` (already done ✅)
- [ ] Test authentication in app
- [ ] Verify users appear in Firebase Console

---

**You're almost there!** 🚀









