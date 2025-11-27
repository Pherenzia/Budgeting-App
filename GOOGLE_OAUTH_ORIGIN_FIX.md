# Google OAuth Origin Registration Fix

## Error
```
The current origin (localhost) isn't registered with Google OAuth client
```

## Solution

You need to register your localhost origin in Google Cloud Console.

### Steps:

1. **Go to Google Cloud Console**
   - Visit: https://console.cloud.google.com/

2. **Navigate to APIs & Services → Credentials**
   - Click on "APIs & Services" in the left sidebar
   - Click on "Credentials"

3. **Find Your OAuth 2.0 Client ID**
   - Look for your web client with ID: `177497700267-0aih9l5ofcke4g52t15le78474rsh4dl`
   - Click on it to edit

4. **Add Authorized JavaScript Origins**
   In the "Authorized JavaScript origins" section, click "ADD URI" and add:
   ```
   http://localhost:8081
   http://localhost:8080
   http://127.0.0.1:8081
   http://127.0.0.1:8080
   ```
   (Add multiple ports for development flexibility)

5. **Verify Authorized Redirect URIs**
   Make sure "Authorized redirect URIs" includes:
   ```
   http://localhost:8081
   http://localhost:8080
   ```

6. **Save**
   - Click "SAVE" at the bottom
   - Wait 1-2 minutes for changes to propagate

7. **Test**
   - Refresh your Flutter app
   - Try Google Sign-In again

## Why This Happens

Google OAuth security requires you to whitelist the exact origins (domain + port) where your app will run. During development, you need to register localhost with the specific port you're using.

## Production Setup

When deploying to production, you'll need to add your production domain:
```
https://yourdomain.com
https://www.yourdomain.com
```

## Quick Link

Direct link to your credentials (if logged in):
https://console.cloud.google.com/apis/credentials?project=budget-tracker-355bd

---

**After making these changes, wait 1-2 minutes and try again!**







