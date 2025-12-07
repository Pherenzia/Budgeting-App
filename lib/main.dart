import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';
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
    // On web, the .env file must be in assets and loaded as an asset
    // The file is listed in pubspec.yaml assets section
    await dotenv.load(fileName: ".env");
    
    // Debug: Check what was loaded
    debugPrint('✅ Environment variables loaded successfully');
    debugPrint('📋 Total variables loaded: ${dotenv.env.length}');
    
    // Print all variable names for debugging (not values for security)
    if (dotenv.env.isNotEmpty) {
      debugPrint('📋 All loaded variable names:');
      dotenv.env.keys.forEach((key) {
        debugPrint('   - $key');
      });
    } else {
      debugPrint('⚠️ WARNING: No environment variables were loaded!');
      debugPrint('⚠️ Check that .env file exists and is in pubspec.yaml assets');
    }
    
    // Verify critical variables are present
    final requiredVars = ['FIREBASE_WEB_API_KEY', 'FIREBASE_WEB_PROJECT_ID', 'GOOGLE_CLIENT_ID'];
    final missingVars = <String>[];
    final foundVars = <String, String>{};
    
    for (var varName in requiredVars) {
      // Try multiple ways to access the variable
      String? value;
      
      // Method 1: Try dotenv.env map
      value = dotenv.env[varName];
      
      // Method 2: Try dotenv.get() with fallback
      if (value == null || value.isEmpty) {
        try {
          value = dotenv.get(varName, fallback: '');
        } catch (_) {
          value = null;
        }
      }
      
      if (value == null || value.isEmpty) {
        debugPrint('❌ $varName: NOT FOUND in .env');
        missingVars.add(varName);
      } else if (value.contains('your_') || value.contains('placeholder') || 
                 value.contains('YOUR_') || value.contains('PLACEHOLDER')) {
        debugPrint('❌ $varName: INVALID (placeholder value detected)');
        missingVars.add(varName);
      } else {
        final preview = value.length > 15 ? '${value.substring(0, 15)}...' : value;
        debugPrint('✅ $varName: FOUND ($preview)');
        foundVars[varName] = value;
      }
    }
    
    if (missingVars.isNotEmpty) {
      debugPrint('❌ Missing variables: ${missingVars.join(", ")}');
      debugPrint('📋 Total variables in .env: ${dotenv.env.length}');
      if (dotenv.env.isNotEmpty) {
        debugPrint('📋 All loaded env keys: ${dotenv.env.keys.join(", ")}');
      } else {
        debugPrint('❌ CRITICAL: No environment variables loaded at all!');
        debugPrint('❌ This usually means:');
        debugPrint('   1. .env file not bundled in web build - run "flutter clean" then rebuild');
        debugPrint('   2. .env file not in pubspec.yaml assets section');
        debugPrint('   3. File encoding issue - ensure UTF-8 encoding');
      }
      throw Exception('Missing or invalid environment variables: ${missingVars.join(", ")}\n'
          'Found ${foundVars.length}/${requiredVars.length} required variables.\n'
          'Total variables loaded: ${dotenv.env.length}\n'
          'Check your .env file format. Variables should be: KEY=value (no spaces around =)\n'
          'If 0 variables loaded, run: flutter clean && flutter pub get && flutter run');
    }
  } catch (e) {
    debugPrint('❌ Error loading .env file: $e');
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
                    '• FIREBASE_WEB_STORAGE_BUCKET\n\n'
                    'See ENV_TEMPLATE.md for the complete template.\n'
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
                    '4. Run: powershell -File scripts/check_env.ps1',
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
    // Initialize Firebase
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase initialized successfully');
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
  
  // Set preferred orientations (only for mobile platforms)
  // Note: SystemChrome.setPreferredOrientations is not supported on web
  // Uncomment for mobile builds:
  // await SystemChrome.setPreferredOrientations([
  //   DeviceOrientation.portraitUp,
  //   DeviceOrientation.portraitDown,
  // ]);
  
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