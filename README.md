# Budget Tracker App

A comprehensive cross-platform budgeting application built with Flutter, following Apple's best practices and design guidelines. The app allows users to track income and expenses, categorize transactions, and view detailed analytics.

## Features

### Core Functionality
- **Transaction Management**: Add, edit, and delete income and expense transactions
- **Categorization**: 12 predefined categories with custom icons
- **Data Persistence**: Local SQLite database for secure data storage
- **Search & Filter**: Find transactions by title, category, or date range
- **Analytics**: Visual charts and insights for financial analysis

### Design & UX
- **Apple Design Guidelines**: Follows Human Interface Guidelines for iOS
- **Material Design 3**: Modern Material Design for Android and Web
- **Dark Mode Support**: Automatic theme switching based on system preference
- **Responsive Design**: Optimized for mobile, tablet, and web platforms
- **Accessibility**: Screen reader support and proper contrast ratios

### Analytics & Insights
- **Balance Overview**: Real-time income, expense, and balance tracking
- **Category Analysis**: Pie charts showing expense distribution
- **Monthly Reports**: Detailed monthly financial summaries
- **Trend Analysis**: Income vs expenses comparison charts
- **Top Categories**: Most used spending categories

## Technology Stack

- **Framework**: Flutter 3.0+
- **State Management**: Provider pattern
- **Database**: SQLite with sqflite package
- **Charts**: fl_chart for data visualization
- **UI Components**: Custom widgets following Apple's design principles
- **Platforms**: iOS, Android, Web

## Getting Started

### Prerequisites

- Flutter SDK (3.0 or higher)
- Dart SDK (3.0 or higher)
- Android Studio / VS Code
- iOS Simulator (for iOS development)
- Android Emulator (for Android development)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd budgeting-app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   # For iOS
   flutter run -d ios
   
   # For Android
   flutter run -d android
   
   # For Web
   flutter run -d chrome
   ```

### Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── transaction.dart      # Transaction data model
├── providers/
│   └── budget_provider.dart  # State management
├── screens/
│   ├── home_screen.dart      # Main dashboard
│   ├── add_transaction_screen.dart
│   ├── transactions_screen.dart
│   └── analytics_screen.dart
├── services/
│   └── database_service.dart # SQLite database operations
├── utils/
│   └── app_theme.dart        # Theme configuration
└── widgets/
    ├── balance_card.dart     # Balance overview widget
    ├── quick_actions.dart    # Action buttons
    └── recent_transactions.dart
```

## Apple Best Practices Implementation

### Design Guidelines
- **Typography**: SF Pro Display font family with proper font weights
- **Colors**: Apple's system colors (blue, green, red, orange)
- **Spacing**: Consistent 8pt grid system
- **Corner Radius**: 12-16px for cards and buttons
- **Elevation**: Subtle shadows and depth

### UI/UX Principles
- **Clarity**: Clear visual hierarchy and readable text
- **Deference**: Content-focused design with minimal chrome
- **Depth**: Meaningful use of layers and shadows
- **Direct Manipulation**: Intuitive touch interactions
- **Feedback**: Visual and haptic feedback for actions

### Accessibility
- **VoiceOver Support**: Proper semantic labels
- **Dynamic Type**: Scalable text sizes
- **High Contrast**: Adequate color contrast ratios
- **Touch Targets**: Minimum 44pt touch areas

## Database Schema

### Transactions Table
```sql
CREATE TABLE transactions(
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  amount REAL NOT NULL,
  type INTEGER NOT NULL,
  category INTEGER NOT NULL,
  date INTEGER NOT NULL,
  note TEXT
)
```

## Deployment

### iOS App Store
1. Configure iOS signing and provisioning
2. Update version in `pubspec.yaml`
3. Build release version: `flutter build ios --release`
4. Archive and upload via Xcode

### Google Play Store
1. Configure Android signing
2. Update version in `pubspec.yaml`
3. Build APK: `flutter build apk --release`
4. Upload to Google Play Console

### Web Deployment
1. Build web version: `flutter build web`
2. Deploy to hosting service (Firebase, Netlify, etc.)

## Contributing

1. Fork the repository
2. Create a feature branch
3. Follow the existing code style and patterns
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the Apache License 2.0 - see the [LICENSE](LICENSE) file for details.

## Support

For support and questions:
- Create an issue in the repository
- Check the documentation
- Review the code examples

## Roadmap

- [ ] Cloud sync with iCloud/Google Drive
- [ ] Budget goals and alerts
- [ ] Export to PDF/CSV
- [ ] Recurring transactions
- [ ] Multiple currencies
- [ ] Bill reminders
- [ ] Investment tracking
- [ ] Family sharing 