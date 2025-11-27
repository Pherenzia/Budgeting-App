# User Profile & Authentication System

## Overview

A comprehensive user profile and authentication system built for Flutter that works seamlessly across **iOS**, **Web**, and **Android** platforms using Firebase Authentication and Firestore.

## ✨ Features

### Authentication Methods
- ✅ **Google Sign-In** - One-tap authentication with Google
- ✅ **Email/Password** - Traditional email-based registration and login
- ✅ **Password Reset** - Secure password recovery via email
- ✅ **Email Verification** - Optional email verification for accounts

### User Profile Management
- ✅ **Complete Profile System** - Store user information in Firestore
- ✅ **Profile Editing** - Update display name, bio, phone, etc.
- ✅ **Budget Settings** - Set monthly budget and currency preferences
- ✅ **Account Management** - Sign out and delete account options
- ✅ **Real-time Sync** - Profile updates sync instantly across devices

### Cross-Platform Support
- ✅ **iOS** - Full support with native Google Sign-In
- ✅ **Web** - Works in all modern browsers
- ✅ **Android** - Native Android authentication

## 📁 File Structure

### Models
```
lib/models/
├── user_profile.dart        # UserProfile model with all user data
└── transaction.dart          # Existing transaction model
```

### Services
```
lib/services/
├── auth_service.dart            # Firebase authentication methods
├── user_profile_service.dart    # User profile CRUD operations
├── database_service.dart        # Local database (existing)
└── cloud_database_service.dart  # Cloud sync (existing)
```

### Providers (State Management)
```
lib/providers/
├── auth_provider.dart           # Authentication state
├── user_profile_provider.dart   # User profile state
└── budget_provider.dart         # Budget data state (existing)
```

### Screens
```
lib/screens/
├── auth_screen.dart             # Comprehensive login/register screen
├── login_screen.dart            # Original Google-only login (existing)
├── user_profile_screen.dart     # User profile management screen
├── home_screen.dart             # Main app screen (existing)
└── ... (other screens)
```

## 🚀 Setup Instructions

### 1. Enable Firebase Authentication

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Navigate to **Authentication** → **Sign-in method**
4. Enable the following providers:
   - **Email/Password**
   - **Google**

### 2. Configure Platform-Specific Settings

#### iOS Configuration

1. **Update `ios/Runner/Info.plist`:**
```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>com.googleusercontent.apps.YOUR_CLIENT_ID</string>
    </array>
  </dict>
</array>
```

2. **Get your iOS Client ID:**
   - Download `GoogleService-Info.plist` from Firebase Console
   - Find `REVERSED_CLIENT_ID` value
   - Replace `YOUR_CLIENT_ID` above

#### Android Configuration

1. **Download `google-services.json`:**
   - Place it in `android/app/` directory

2. **Update `android/build.gradle`:**
```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.3.15'
}
```

3. **Update `android/app/build.gradle`:**
```gradle
apply plugin: 'com.google.gms.google-services'

dependencies {
    implementation 'com.google.firebase:firebase-auth'
}
```

#### Web Configuration

1. **Update `web/index.html`:**
```html
<script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-auth-compat.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.7.1/firebase-firestore-compat.js"></script>
```

### 3. Update Dependencies

Uncomment the Firebase packages in `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  provider: ^6.1.1
  
  # Firebase & Authentication
  firebase_core: ^2.24.2
  firebase_auth: ^4.15.3
  cloud_firestore: ^4.13.6
  google_sign_in: ^6.1.6
  
  # Other dependencies...
```

Run:
```bash
flutter pub get
```

### 4. Initialize Firebase in Main

Update `lib/main.dart`:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:budgeting_app/providers/user_profile_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  runApp(const BudgetingApp());
}

class BudgetingApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => BudgetProvider()),
        ChangeNotifierProvider(create: (_) => UserProfileProvider()),
      ],
      child: MaterialApp(
        // ... app configuration
      ),
    );
  }
}
```

## 📱 Usage Examples

### Using the Authentication Screen

```dart
import 'package:budgeting_app/screens/auth_screen.dart';

// Navigate to auth screen
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const AuthScreen()),
);
```

### Accessing User Profile Data

```dart
import 'package:provider/provider.dart';
import 'package:budgeting_app/providers/user_profile_provider.dart';

// In your widget
final profileProvider = Provider.of<UserProfileProvider>(context);
final profile = profileProvider.userProfile;

// Display user info
Text(profile?.displayName ?? 'Anonymous');
Text(profile?.email ?? '');
Text('Budget: \$${profile?.monthlyBudget ?? 0}');
```

### Updating User Profile

```dart
final profileProvider = context.read<UserProfileProvider>();

// Update display name
await profileProvider.updateDisplayName('John Doe');

// Update monthly budget
await profileProvider.updateMonthlyBudget(2000.0);

// Update currency
await profileProvider.updateCurrency('EUR');
```

### Authentication Methods

```dart
final authService = context.read<AuthService>();

// Email/Password Sign In
await authService.signInWithEmailAndPassword(
  email: 'user@example.com',
  password: 'password123',
);

// Email/Password Registration
await authService.registerWithEmailAndPassword(
  email: 'user@example.com',
  password: 'password123',
  displayName: 'John Doe',
);

// Google Sign In
await authService.signInWithGoogle();

// Password Reset
await authService.sendPasswordResetEmail('user@example.com');

// Sign Out
await authService.signOut();
```

## 🔥 Firestore Data Structure

### Users Collection

```
/users/{userId}
├── uid: string
├── email: string
├── displayName: string
├── photoURL: string
├── phoneNumber: string
├── dateOfBirth: string (ISO 8601)
├── bio: string
├── currency: string (default: "USD")
├── monthlyBudget: number
├── preferences: map
├── createdAt: timestamp
├── lastSignIn: timestamp
└── updatedAt: timestamp
```

### User Transactions (Sub-collection)

```
/users/{userId}/transactions/{transactionId}
├── id: string
├── title: string
├── amount: number
├── type: number (0=income, 1=expense)
├── category: number
├── date: string (ISO 8601)
├── note: string
├── createdAt: timestamp
└── updatedAt: timestamp
```

## 🎨 Customization

### Adding Custom Profile Fields

1. **Update the UserProfile model** (`lib/models/user_profile.dart`):
```dart
class UserProfile {
  final String? customField;
  
  UserProfile({
    // ... existing fields
    this.customField,
  });
  
  Map<String, dynamic> toMap() {
    return {
      // ... existing fields
      'customField': customField,
    };
  }
}
```

2. **Add service methods** (`lib/services/user_profile_service.dart`):
```dart
Future<bool> updateCustomField(String uid, String value) async {
  return await updateUserProfile(uid, {'customField': value});
}
```

3. **Add provider methods** (`lib/providers/user_profile_provider.dart`):
```dart
Future<bool> updateCustomField(String value) async {
  if (_userProfile == null) return false;
  
  final success = await _profileService.updateCustomField(
    _userProfile!.uid,
    value,
  );
  
  if (success) {
    _userProfile = _userProfile!.copyWith(customField: value);
    notifyListeners();
  }
  
  return success;
}
```

## 🔒 Security Rules

Add these Firestore security rules:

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

## 🧪 Testing

### Test Authentication
```dart
// Test email sign in
await authService.signInWithEmailAndPassword(
  email: 'test@example.com',
  password: 'testpass123',
);

// Verify user is signed in
assert(authService.currentUser != null);
```

### Test Profile Management
```dart
// Create test profile
final profile = UserProfile(
  uid: 'test-uid',
  email: 'test@example.com',
  displayName: 'Test User',
  createdAt: DateTime.now(),
);

await profileService.createUserProfile(profile);
```

## 🐛 Troubleshooting

### Common Issues

1. **Google Sign-In not working on iOS:**
   - Ensure `REVERSED_CLIENT_ID` is correctly added to Info.plist
   - Check that GoogleService-Info.plist is in the iOS project

2. **Firebase not initializing on Web:**
   - Verify Firebase scripts are loaded in index.html
   - Check browser console for errors

3. **Firestore permission errors:**
   - Verify security rules are properly configured
   - Ensure user is authenticated before accessing Firestore

4. **Profile not syncing:**
   - Check internet connection
   - Verify Firestore indexes are created
   - Check Firebase Console for quota limits

## 📚 Additional Resources

- [Firebase Authentication Documentation](https://firebase.google.com/docs/auth)
- [Cloud Firestore Documentation](https://firebase.google.com/docs/firestore)
- [Flutter Firebase Integration](https://firebase.flutter.dev/)
- [Google Sign-In for Flutter](https://pub.dev/packages/google_sign_in)

## 🎯 Next Steps

1. **Enable Firebase in your project** (uncomment Firebase packages in pubspec.yaml)
2. **Configure platform-specific settings** (iOS, Android, Web)
3. **Initialize Firebase in main.dart**
4. **Add providers to your widget tree**
5. **Test authentication flows**
6. **Customize user profile fields** as needed

---

## 📝 Summary

You now have a complete user authentication and profile management system that:
- ✅ Works on iOS, Web, and Android
- ✅ Supports multiple authentication methods
- ✅ Stores user profiles in Firestore
- ✅ Syncs data across devices in real-time
- ✅ Follows Flutter best practices
- ✅ Uses Provider for state management
- ✅ Includes comprehensive error handling

The system is ready to use and can be easily customized to fit your specific needs!









