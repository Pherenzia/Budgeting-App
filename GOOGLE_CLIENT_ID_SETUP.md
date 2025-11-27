# 🔑 Google Sign-In Client ID Setup

## Why You Need This

Google Sign-In on web requires a **Client ID** from your Firebase project's OAuth configuration.

---

## 📍 How to Get Your Google Client ID

### Step 1: Go to Firebase Console

1. Open: [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **budget-tracker-355bd**

### Step 2: Get Web Client ID

#### Method A: From Authentication Settings

1. Click **Authentication** in the left sidebar
2. Click **Sign-in method** tab
3. Click on **Google** provider
4. Scroll to **Web SDK configuration** section
5. Look for: **"Web client ID"**
6. Copy the **complete client ID** (looks like: `123456789-abcdefghijk.apps.googleusercontent.com`)

#### Method B: From Project Settings

1. Click the **gear icon** ⚙️ next to "Project Overview"
2. Select **Project settings**
3. Scroll to **Your apps** section
4. Find your **Web app** (the one with app ID: `1:177497700267:web:90e22cdc02bdb6fab704ee`)
5. Look for **"Web client ID"** in the config

### Step 3: Update index.html

1. Open `web/index.html` in your project
2. Find this line:
   ```html
   <meta name="google-signin-client_id" content="177497700267-YOUR_CLIENT_ID_HERE.apps.googleusercontent.com"/>
   ```
3. Replace `177497700267-YOUR_CLIENT_ID_HERE` with your **actual Client ID**
4. Save the file

### Step 4: Rebuild/Restart

If the app is running:
```bash
# Press 'r' in the terminal for hot restart
# OR
flutter run -d chrome --web-port=8081
```

---

## 🔍 What Your Client ID Looks Like

**Format:**
```
XXXXXXXXXX-XXXXXXXXXXXXXXXXXXXXXXXXXXX.apps.googleusercontent.com
```

**Example:**
```
177497700267-a1b2c3d4e5f6g7h8i9j0k1l2m3n4o5p6.apps.googleusercontent.com
```

---

## ⚠️ Common Issues

### "Client ID not found in Firebase Console"

**Solution:**
1. You may need to **enable Google Sign-In** first
2. Go to Authentication → Sign-in method
3. Click on **Google**
4. Toggle **Enable**
5. Click **Save**
6. The Web client ID will now appear

### "Invalid Client ID"

**Solution:**
- Make sure you copied the **entire client ID**
- It should end with `.apps.googleusercontent.com`
- No extra spaces or characters
- It should start with your project number (177497700267)

### "Google Sign-In still not working"

**Check these:**

1. **Firebase Authentication enabled?**
   - Firebase Console → Authentication → Google → Enabled ✅

2. **Authorized domains set?**
   - Authentication → Settings → Authorized domains
   - Should include: `localhost`
   - Add your deployment domain if deployed

3. **Client ID correct in index.html?**
   - Verify it matches the one in Firebase Console
   - Rebuild after changing: `flutter build web`

---

## 🧪 Test Google Sign-In

After setting up the Client ID:

1. Run your app: `flutter run -d chrome`
2. Click the **Login button** (person icon in app bar)
3. Click **Continue with Google**
4. Select your Google account
5. You should be signed in!

---

## 📝 Quick Reference

**Current Placeholder in index.html:**
```html
<meta name="google-signin-client_id" content="177497700267-YOUR_CLIENT_ID_HERE.apps.googleusercontent.com"/>
```

**What you need:**
- Go to: Firebase Console → Project Settings → Your Web App
- Look for: **Web client ID**
- Replace: The entire placeholder with the real Client ID

---

## 🎯 Alternative: Get from Google Cloud Console

If you can't find it in Firebase:

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your Firebase project
3. Go to **APIs & Services** → **Credentials**
4. Look for **OAuth 2.0 Client IDs**
5. Find the one for **Web client**
6. Copy the **Client ID**

---

## ✅ Checklist

- [ ] Firebase project selected: budget-tracker-355bd
- [ ] Google Sign-In enabled in Authentication
- [ ] Web Client ID copied from Firebase Console
- [ ] Client ID added to web/index.html
- [ ] File saved
- [ ] App restarted/rebuilt
- [ ] Tested Google Sign-In in browser

---

**Once you add the correct Client ID, Google Sign-In will work!** 🎉







