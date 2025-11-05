# Budget Tracker App

A cross-platform budgeting application built with Flutter that allows users to track their income and expenses with Google Sign-In for data synchronization across multiple platforms.

## Features

- **Cross-Platform Support**: Works on iOS, Android, and Web
- **Google Sign-In**: Secure authentication with Google accounts
- **Cloud Sync**: Data synchronization across devices using Firebase
- **Beautiful UI**: Modern design with light/dark theme support
- **Analytics**: Comprehensive spending analytics with charts
- **Data Persistence**: Local storage with cloud backup
- **Real-time Updates**: Live data synchronization

## Screenshots

- Home Dashboard with balance overview
- Transaction management
- Analytics with pie charts and bar graphs
- Google Sign-In integration
- Cross-platform sync functionality

## Setup Instructions

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Firebase project
- Google Cloud Console access

### 1. Clone the Repository

```bash
git clone <repository-url>
cd budgeting-app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Firebase Setup

#### Create a Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter your project name (e.g., "budget-tracker-app")
4. Follow the setup wizard

#### Enable Authentication

1. In Firebase Console, go to "Authentication"
2. Click "Get started"
3. Go to "Sign-in method" tab
4. Enable "Google" provider
5. Add your authorized domains

#### Enable Firestore Database

1. In Firebase Console, go to "Firestore Database"
2. Click "Create database"
3. Choose "Start in test mode" (for development)
4. Select a location for your database

#### Get Firebase Configuration

1. In Firebase Console, go to Project Settings
2. Scroll down to "Your apps" section
3. Click the web icon (</>) to add a web app
4. Register your app and copy the configuration

### 4. Configure Firebase

#### For Web Platform

Update `web/index.html` with your Firebase configuration:

```javascript
const firebaseConfig = {
  apiKey: "YOUR_API_KEY",
  authDomain: "YOUR_AUTH_DOMAIN",
  projectId: "YOUR_PROJECT_ID",
  storageBucket: "YOUR_STORAGE_BUCKET",
  messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
  appId: "YOUR_APP_ID",
  measurementId: "YOUR_MEASUREMENT_ID"
};
```

#### For Android Platform

1. Download `google-services.json` from Firebase Console
2. Place it in `android/app/` directory
3. Update `android/build.gradle`:

```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

4. Update `android/app/build.gradle`:

```gradle
apply plugin: 'com.google.gms.google-services'
```

#### For iOS Platform

1. Download `GoogleService-Info.plist` from Firebase Console
2. Add it to your iOS project using Xcode
3. Update `ios/Runner/Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
    <dict>
        <key>CFBundleURLName</key>
        <string>REVERSED_CLIENT_ID</string>
        <key>CFBundleURLSchemes</key>
        <array>
            <string>YOUR_REVERSED_CLIENT_ID</string>
        </array>
    </dict>
</array>
```

### 5. Google Sign-In Configuration

#### For Web Platform

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Select your project
3. Go to "APIs & Services" > "Credentials"
4. Create an OAuth 2.0 Client ID for web application
5. Add your domain to authorized origins

#### For Android Platform

1. In Google Cloud Console, create an OAuth 2.0 Client ID for Android
2. Use your app's package name and SHA-1 fingerprint
3. Download the updated `google-services.json`

#### For iOS Platform

1. In Google Cloud Console, create an OAuth 2.0 Client ID for iOS
2. Use your app's bundle identifier
3. Download the updated `GoogleService-Info.plist`

### 6. Run the Application

#### Web Platform

```bash
flutter run -d chrome --web-port 8080
```

#### Android Platform

```bash
flutter run -d android
```

#### iOS Platform

```bash
flutter run -d ios
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── transaction.dart      # Transaction data model
├── providers/
│   ├── auth_provider.dart    # Authentication state management
│   └── budget_provider.dart  # Budget data state management
├── screens/
│   ├── login_screen.dart     # Google Sign-In screen
│   ├── home_screen.dart      # Main dashboard
│   ├── add_transaction_screen.dart
│   ├── transactions_screen.dart
│   └── analytics_screen.dart
├── services/
│   ├── auth_service.dart     # Firebase authentication
│   ├── database_service.dart # Local database operations
│   └── cloud_database_service.dart # Cloud sync operations
├── utils/
│   └── app_theme.dart        # Theme configuration
└── widgets/
    ├── balance_card.dart
    ├── quick_actions.dart
    ├── recent_transactions.dart
    └── expense_pie_chart.dart
```

## Key Features Implementation

### Authentication Flow

1. **Login Screen**: Beautiful welcome screen with Google Sign-In
2. **Auth Provider**: Manages authentication state across the app
3. **Auto Navigation**: Automatically navigates to home screen after sign-in
4. **Sign Out**: Secure sign-out with confirmation dialog

### Data Synchronization

1. **Local Storage**: SQLite for mobile, SharedPreferences for web
2. **Cloud Storage**: Firestore for cross-platform data sync
3. **Sync Operations**: Upload to cloud and download from cloud
4. **Real-time Updates**: Automatic sync when data changes

### User Interface

1. **Responsive Design**: Works on all screen sizes
2. **Theme Support**: Light and dark mode with system preference
3. **Modern UI**: Material Design 3 with custom theming
4. **Accessibility**: Proper contrast ratios and readable fonts

## Security Considerations

- **Google OAuth**: Secure authentication through Google
- **Firebase Security Rules**: Configure Firestore security rules
- **Data Privacy**: User data is isolated per account
- **Secure Storage**: Local data is encrypted where possible

## Deployment

### Web Deployment

```bash
flutter build web
```

Deploy the `build/web` folder to your hosting service.

### Android Deployment

```bash
flutter build apk --release
```

### iOS Deployment

```bash
flutter build ios --release
```

## Troubleshooting

### Common Issues

1. **Firebase Configuration**: Ensure all configuration files are properly set up
2. **Google Sign-In**: Verify OAuth client IDs are correctly configured
3. **Dependencies**: Run `flutter pub get` after adding new dependencies
4. **Platform Issues**: Check platform-specific setup requirements

### Debug Mode

For debugging authentication issues:

```bash
flutter run --debug
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Check the troubleshooting section
- Review Firebase documentation

## Acknowledgments

- Flutter team for the amazing framework
- Firebase for backend services
- Google for authentication services
- The open-source community for various packages used 