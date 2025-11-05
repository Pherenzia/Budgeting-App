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
import 'package:budgeting_app/services/auth_service.dart';
import 'package:budgeting_app/screens/home_screen.dart';
import 'package:budgeting_app/screens/login_screen.dart';
import 'package:budgeting_app/utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load environment variables
  await dotenv.load(fileName: ".env");
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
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