import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:budgeting_app/providers/budget_provider.dart';
import 'package:budgeting_app/providers/auth_provider.dart';
import 'package:budgeting_app/providers/user_profile_provider.dart';
import 'package:budgeting_app/providers/recurring_transaction_provider.dart';
import 'package:budgeting_app/providers/category_budget_provider.dart';
import 'package:budgeting_app/providers/savings_budget_provider.dart';
import 'package:budgeting_app/providers/savings_goal_provider.dart';
import 'package:budgeting_app/services/auth_service.dart';
import 'package:budgeting_app/screens/home_screen.dart';
import 'package:budgeting_app/utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  try {
    await dotenv.load(fileName: ".env");
    final requiredVars = [
      'FIREBASE_WEB_API_KEY',
      'FIREBASE_WEB_APP_ID',
      'FIREBASE_WEB_AUTH_DOMAIN',
      'FIREBASE_WEB_MESSAGING_SENDER_ID',
      'FIREBASE_WEB_PROJECT_ID',
      'FIREBASE_WEB_STORAGE_BUCKET',
      'GOOGLE_CLIENT_ID',
    ];
    final missingVars = <String>[];

    for (final varName in requiredVars) {
      final value = dotenv.env[varName]?.trim() ?? '';
      if (value.isEmpty ||
          value.contains('your_') ||
          value.contains('placeholder') ||
          value.contains('YOUR_') ||
          value.contains('PLACEHOLDER')) {
        missingVars.add(varName);
      }
    }

    if (missingVars.isNotEmpty) {
      throw Exception('Missing or invalid environment variables: ${missingVars.join(", ")}');
    }
  } catch (e) {
    // Show error screen instead of crashing
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Environment Configuration Error',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  e.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Missing or Invalid Environment Variables',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Your .env file is missing required variables.\n\n'
                    'Required variables:\n'
                    '• FIREBASE_WEB_API_KEY\n'
                    '• FIREBASE_WEB_PROJECT_ID\n'
                    '• GOOGLE_CLIENT_ID\n'
                    '• FIREBASE_WEB_APP_ID\n'
                    '• FIREBASE_WEB_AUTH_DOMAIN\n'
                  '• FIREBASE_WEB_MESSAGING_SENDER_ID\n'
                    '• FIREBASE_WEB_STORAGE_BUCKET\n\n'
                    'See env.example for the complete template.\n'
                    'Get values from Firebase Console → Project Settings.',
                    textAlign: TextAlign.left,
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'How to fix:',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    '1. Check your .env file in the project root\n'
                    '2. Ensure all FIREBASE_WEB_* variables are set\n'
                    '3. Get values from Firebase Console → Project Settings\n'
                    '4. Rebuild after updating the .env file',
                    textAlign: TextAlign.left,
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ));
    return;
  }
  
  try {
    if (kIsWeb) {
      final options = FirebaseOptions(
        apiKey: dotenv.get('FIREBASE_WEB_API_KEY'),
        appId: dotenv.get('FIREBASE_WEB_APP_ID'),
        authDomain: dotenv.get('FIREBASE_WEB_AUTH_DOMAIN'),
        messagingSenderId: dotenv.get('FIREBASE_WEB_MESSAGING_SENDER_ID'),
        projectId: dotenv.get('FIREBASE_WEB_PROJECT_ID'),
        storageBucket: dotenv.get('FIREBASE_WEB_STORAGE_BUCKET'),
      );
      await Firebase.initializeApp(options: options);
    } else {
      await Firebase.initializeApp();
    }
  } catch (e, stackTrace) {
    debugPrint('❌ Error initializing Firebase: $e');
    debugPrint('Stack trace: $stackTrace');
    // Show error to user
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Firebase Initialization Error',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  e.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Please check your .env file and Firebase configuration.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    ));
    return;
  }
  
  runApp(const BudgetingApp());
}

class BudgetingApp extends StatefulWidget {
  const BudgetingApp({super.key});

  @override
  State<BudgetingApp> createState() => _BudgetingAppState();
}

class _BudgetingAppState extends State<BudgetingApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void toggleTheme() {
    setState(() {
      if (_themeMode == ThemeMode.light) {
        _themeMode = ThemeMode.dark;
      } else if (_themeMode == ThemeMode.dark) {
        _themeMode = ThemeMode.system;
      } else {
        _themeMode = ThemeMode.light;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Services
        Provider<AuthService>(create: (_) => AuthService()),
        
        // State Providers
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider()..initialize(),
        ),
        ChangeNotifierProvider<BudgetProvider>(
          create: (_) => BudgetProvider(),
        ),
        ChangeNotifierProvider<UserProfileProvider>(
          create: (_) => UserProfileProvider(),
        ),
        ChangeNotifierProvider<RecurringTransactionProvider>(
          create: (_) => RecurringTransactionProvider(),
        ),
        ChangeNotifierProvider<CategoryBudgetProvider>(
          create: (_) => CategoryBudgetProvider(),
        ),
        ChangeNotifierProvider<SavingsBudgetProvider>(
          create: (_) => SavingsBudgetProvider(),
        ),
        ChangeNotifierProvider<SavingsGoalProvider>(
          create: (_) => SavingsGoalProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Budget Tracker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeMode,
        home: HomeScreen(onThemeToggle: toggleTheme),
      ),
    );
  }
} 