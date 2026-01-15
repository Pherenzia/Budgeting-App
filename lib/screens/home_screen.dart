import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/providers/budget_provider.dart';
import 'package:budgeting_app/providers/auth_provider.dart';
import 'package:budgeting_app/providers/user_profile_provider.dart';
import 'package:budgeting_app/providers/recurring_transaction_provider.dart';
import 'package:budgeting_app/providers/category_budget_provider.dart';
import 'package:budgeting_app/providers/savings_budget_provider.dart';
import 'package:budgeting_app/providers/savings_goal_provider.dart';
import 'package:budgeting_app/widgets/balance_card.dart';
import 'package:budgeting_app/widgets/savings_budget_card.dart';
import 'package:budgeting_app/screens/savings_goals_screen.dart';
import 'package:budgeting_app/widgets/quick_actions.dart';
import 'package:budgeting_app/widgets/recent_transactions.dart';
import 'package:budgeting_app/widgets/expense_pie_chart.dart';
import 'package:budgeting_app/screens/add_transaction_screen.dart';
import 'package:budgeting_app/screens/transactions_screen.dart';
import 'package:budgeting_app/screens/analytics_screen.dart';
import 'package:budgeting_app/screens/auth_screen.dart';
import 'package:budgeting_app/screens/user_profile_screen.dart';
import 'package:budgeting_app/screens/recurring_transactions_screen.dart';
import 'package:budgeting_app/screens/category_budgets_screen.dart';
import 'package:budgeting_app/widgets/quick_add_subscription_sheet.dart';
import 'package:budgeting_app/widgets/budget_warnings_widget.dart';
import 'package:budgeting_app/widgets/upcoming_recurring_calendar.dart';
import 'package:budgeting_app/widgets/encryption_password_dialog.dart';
import 'package:budgeting_app/services/encryption_service.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;

  const HomeScreen({
    super.key,
    required this.onThemeToggle,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showAsHours = false;

  @override
  void initState() {
    super.initState();
    // Initialize data when the screen loads and listen to auth changes
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = context.read<AuthProvider>();
      final budgetProvider = context.read<BudgetProvider>();
      final profileProvider = context.read<UserProfileProvider>();
      final savingsBudgetProvider = context.read<SavingsBudgetProvider>();
      final savingsGoalProvider = context.read<SavingsGoalProvider>();
      
      // Handle initial auth state
      budgetProvider.handleAuthStateChange(authProvider.user);
      
      // Handle initial profile state
      if (authProvider.user != null) {
        // Check if encryption needs to be initialized
        await _checkAndInitializeEncryption(authProvider);
        
        profileProvider.initialize(authProvider.user!.uid);
        
        // Load savings budget for current month
        final now = DateTime.now();
        savingsBudgetProvider.loadSavingsBudget(now.year, now.month);
        savingsBudgetProvider.loadSavingsBudgetConfig();
        
        // Load savings goals
        savingsGoalProvider.loadSavingsGoals();
        
        // Process recurring transactions on startup
        _processRecurringTransactions();
      }
      
      // Listen to auth state changes
      authProvider.addListener(_onAuthStateChanged);
    });
  }
  
  /// Check if encryption is initialized and prompt for password if needed
  Future<void> _checkAndInitializeEncryption(AuthProvider authProvider) async {
    if (!mounted || authProvider.user == null) return;
    
    final encryptionService = EncryptionService();
    
    // Try to load from local storage first
    final loadedFromLocal = await encryptionService.initializeFromLocal();
    
    if (loadedFromLocal) {
      debugPrint('✅ Encryption loaded from local storage');
      return;
    }
    
    // Check if encryption is enabled for this user
    final isEncryptionEnabled = await encryptionService.isEncryptionEnabled(authProvider.user!.uid);
    
    if (!mounted) return;
    
    // Show password dialog
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // Prevent dismissing without password
      builder: (context) => EncryptionPasswordDialog(
        isFirstTime: !isEncryptionEnabled,
        userEmail: authProvider.user!.email,
      ),
    );
    
    if (result == true && mounted) {
      debugPrint('✅ Encryption initialized successfully');
    } else if (result == false && mounted) {
      // User cancelled - might want to show a message or handle differently
      debugPrint('⚠️ Encryption initialization cancelled');
    }
  }

  Future<void> _processRecurringTransactions() async {
    final recurringProvider = context.read<RecurringTransactionProvider>();
    final budgetProvider = context.read<BudgetProvider>();
    
    try {
      // Process recurring transactions
      final newTransactions = await recurringProvider.processRecurringTransactions();
      
      // Add new transactions to budget
      for (var transaction in newTransactions) {
        await budgetProvider.addTransaction(transaction);
      }
    } catch (e) {
      debugPrint('Error processing recurring transactions: $e');
    }
  }

  @override
  void dispose() {
    // Remove listener when widget is disposed
    final authProvider = context.read<AuthProvider>();
    authProvider.removeListener(_onAuthStateChanged);
    super.dispose();
  }

  void _onAuthStateChanged() async {
    if (!mounted) return;
    final authProvider = context.read<AuthProvider>();
    final budgetProvider = context.read<BudgetProvider>();
    final profileProvider = context.read<UserProfileProvider>();
    final recurringProvider = context.read<RecurringTransactionProvider>();
    final categoryBudgetProvider = context.read<CategoryBudgetProvider>();
    final savingsBudgetProvider = context.read<SavingsBudgetProvider>();
    final savingsGoalProvider = context.read<SavingsGoalProvider>();
    
    // Handle budget data changes
    budgetProvider.handleAuthStateChange(authProvider.user);
    
    // Handle user profile changes
    if (authProvider.user == null) {
      // User logged out - clear profile and budgets
      profileProvider.clearProfile();
      categoryBudgetProvider.clearAllData();
      savingsBudgetProvider.clearAllData();
      savingsGoalProvider.clearAllData();
    } else {
      // Check if encryption needs to be initialized
      await _checkAndInitializeEncryption(authProvider);
      
      if (!mounted) return;
      
      // User logged in - initialize profile
      profileProvider.initialize(authProvider.user!.uid);
      
      // Load recurring transactions
      recurringProvider.loadRecurringTransactions();
      
      // Load budgets for current month
      final now = DateTime.now();
      categoryBudgetProvider.loadCategoryBudgets(now.year, now.month);
      categoryBudgetProvider.loadBudgetConfigs();
      
      // Load savings goals
      savingsGoalProvider.loadSavingsGoals();
      savingsBudgetProvider.loadSavingsBudget(now.year, now.month);
      savingsBudgetProvider.loadSavingsBudgetConfig();
      
      // Process recurring transactions
      _processRecurringTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: Consumer<BudgetProvider>(
        builder: (context, budgetProvider, child) {
          final profile = context.watch<UserProfileProvider>().userProfile;
          final hourlyWage = profile?.hourlyWage;
          final hasValidWage = hourlyWage != null && hourlyWage > 0;

          if (!hasValidWage && _showAsHours) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted && _showAsHours) {
                setState(() => _showAsHours = false);
              }
            });
          }

          final showAsHours = hasValidWage ? _showAsHours : false;

          return CustomScrollView(
            slivers: [
              // App Bar with theme toggle and analytics
              SliverAppBar(
                expandedHeight: 120,
                floating: false,
                pinned: true,
                backgroundColor: theme.colorScheme.surface,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                flexibleSpace: Stack(
                  fit: StackFit.expand,
                  children: [
                    FlexibleSpaceBar(
                      title: Text(
                        'Budget Tracker',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      centerTitle: true,
                      titlePadding: const EdgeInsets.only(left: 0, right: 0, bottom: 16),
                    ),
                    // Date in top left - Apple-style design
                    Positioned(
                      top: 0,
                      left: 0,
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 0, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Day of week
                              Text(
                                DateFormat('EEEE').format(DateTime.now()),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                                  fontWeight: FontWeight.w400,
                                  fontSize: 13,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              // Date
                              Text(
                                DateFormat('MMMM d').format(DateTime.now()),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                actions: [
                  IconButton(
                    onPressed: () => _navigateToAnalytics(context),
                    icon: Icon(
                      Icons.analytics_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    tooltip: 'Analytics',
                  ),
                  IconButton(
                    onPressed: widget.onThemeToggle,
                    icon: Icon(
                      theme.brightness == Brightness.dark
                          ? Icons.light_mode
                          : Icons.dark_mode,
                      color: theme.colorScheme.primary,
                    ),
                    tooltip: 'Toggle theme',
                  ),
                  // Profile/Login Button
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      final isAuthenticated = authProvider.isAuthenticated;
                      
                      return IconButton(
                        onPressed: () {
                          if (isAuthenticated) {
                            _navigateToProfile(context);
                          } else {
                            _navigateToAuth(context);
                          }
                        },
                        icon: Icon(
                          isAuthenticated
                              ? Icons.account_circle
                              : Icons.login,
                          color: theme.colorScheme.primary,
                        ),
                        tooltip: isAuthenticated ? 'Profile' : 'Sign In',
                      );
                    },
                  ),
                ],
              ),
              
              // Calendar and Pie Chart Side by Side (moved to top)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Calendar - takes up left half
                      Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 350,
                          child: const UpcomingRecurringCalendar(),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Pie Chart - takes up right half
                      Expanded(
                        flex: 1,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Expense Categories',
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (budgetProvider.expensesByCategory.isNotEmpty)
                                  TextButton(
                                    onPressed: () => _navigateToAnalytics(context),
                                    child: Text(
                                      'View Details',
                                      style: theme.textTheme.labelLarge?.copyWith(
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ExpensePieChart(
                              expensesByCategory: budgetProvider.expensesByCategory,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Balance Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: BalanceCard(
                    balance: budgetProvider.balance,
                    income: budgetProvider.totalIncome,
                    expenses: budgetProvider.totalExpenses,
                    showAsHours: showAsHours,
                    hourlyWage: hourlyWage,
                  ),
                ),
              ),
              
              // Savings Budget Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: SavingsBudgetCard(
                    showAsHours: showAsHours,
                    hourlyWage: hourlyWage,
                  ),
                ),
              ),
              
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              
              // Savings Goals Section
              Consumer<SavingsGoalProvider>(
                builder: (context, savingsGoalProvider, child) {
                  final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
                  
                  // Sort by deadline (soonest first), then take top 3
                  final activeGoals = savingsGoalProvider.activeGoals.toList()
                    ..sort((a, b) {
                      // Goals with targetDate come first
                      if (a.targetDate == null && b.targetDate == null) return 0;
                      if (a.targetDate == null) return 1; // No date goes to end
                      if (b.targetDate == null) return -1; // Has date comes first
                      // Sort by date (soonest first)
                      return a.targetDate!.compareTo(b.targetDate!);
                    });
                  final topGoals = activeGoals.take(3).toList();
                  
                  return SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Savings Goals',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (topGoals.isNotEmpty)
                                TextButton(
                                  onPressed: () => _navigateToSavingsGoals(context),
                                  child: const Text('View All'),
                                )
                              else
                                TextButton(
                                  onPressed: () => _navigateToSavingsGoals(context),
                                  child: const Text('Create Goal'),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Card(
                            elevation: 2,
                            child: InkWell(
                              onTap: topGoals.isEmpty ? () => _navigateToSavingsGoals(context) : null,
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: topGoals.isEmpty
                                    ? Column(
                                        children: [
                                          Icon(
                                            Icons.savings_outlined,
                                            size: 48,
                                            color: theme.colorScheme.onSurface.withOpacity(0.3),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'No Savings Goals Yet',
                                            style: theme.textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Create your first savings goal to start tracking your progress!',
                                            textAlign: TextAlign.center,
                                            style: theme.textTheme.bodySmall?.copyWith(
                                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                                            ),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          for (int i = 0; i < topGoals.length; i++) ...[
                                            if (i > 0)
                                              VerticalDivider(
                                                width: 1,
                                                thickness: 1,
                                                color: theme.colorScheme.outline.withOpacity(0.3),
                                              ),
                                            Expanded(
                                              child: GestureDetector(
                                                onTap: () => _navigateToSavingsGoals(context),
                                                child: Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: i == 0 || i == topGoals.length - 1 ? 0 : 8,
                                                  ),
                                                  child: Column(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      // Circular Progress Indicator with Icon
                                                      Stack(
                                                        alignment: Alignment.center,
                                                        children: [
                                                          SizedBox(
                                                            width: 60,
                                                            height: 60,
                                                            child: CircularProgressIndicator(
                                                              value: topGoals[i].progressPercentage / 100.0,
                                                              strokeWidth: 5,
                                                              backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                                              valueColor: AlwaysStoppedAnimation<Color>(
                                                                topGoals[i].isCompleted
                                                                    ? Colors.green
                                                                    : topGoals[i].isOnTrack
                                                                        ? theme.colorScheme.primary
                                                                        : Colors.orange,
                                                              ),
                                                            ),
                                                          ),
                                                          Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              if (topGoals[i].icon != null)
                                                                Text(
                                                                  topGoals[i].icon!,
                                                                  style: const TextStyle(fontSize: 20),
                                                                )
                                                              else
                                                                Icon(
                                                                  Icons.savings,
                                                                  color: topGoals[i].isCompleted
                                                                      ? Colors.green
                                                                      : topGoals[i].isOnTrack
                                                                          ? theme.colorScheme.primary
                                                                          : Colors.orange,
                                                                  size: 20,
                                                                ),
                                                              const SizedBox(height: 2),
                                                              Text(
                                                                '${topGoals[i].progressPercentage.toStringAsFixed(0)}%',
                                                                style: theme.textTheme.bodySmall?.copyWith(
                                                                  fontWeight: FontWeight.bold,
                                                                  color: topGoals[i].isCompleted
                                                                      ? Colors.green
                                                                      : topGoals[i].isOnTrack
                                                                          ? theme.colorScheme.primary
                                                                          : Colors.orange,
                                                                  fontSize: 9,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 8),
                                                      // Goal Name
                                                      Text(
                                                        topGoals[i].name,
                                                        style: theme.textTheme.bodyMedium?.copyWith(
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                        textAlign: TextAlign.center,
                                                        maxLines: 1,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                      const SizedBox(height: 4),
                                                      // Amount
                                                      Text(
                                                        currencyFormat.format(topGoals[i].currentAmount),
                                                        style: theme.textTheme.titleSmall?.copyWith(
                                                          fontWeight: FontWeight.bold,
                                                          color: topGoals[i].isCompleted
                                                              ? Colors.green
                                                              : topGoals[i].isOnTrack
                                                                  ? theme.colorScheme.primary
                                                                  : Colors.orange,
                                                        ),
                                                      ),
                                                      Text(
                                                        'of ${currencyFormat.format(topGoals[i].targetAmount)}',
                                                        style: theme.textTheme.bodySmall?.copyWith(
                                                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                                                          fontSize: 10,
                                                        ),
                                                      ),
                                                      if (topGoals[i].targetDate != null) ...[
                                                        const SizedBox(height: 4),
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.center,
                                                          children: [
                                                            Icon(
                                                              Icons.calendar_today,
                                                              size: 12,
                                                              color: theme.colorScheme.onSurface.withOpacity(0.6),
                                                            ),
                                                            const SizedBox(width: 4),
                                                            Text(
                                                              topGoals[i].daysRemaining != null && topGoals[i].daysRemaining! > 0
                                                                  ? '${topGoals[i].daysRemaining}d'
                                                                  : topGoals[i].daysRemaining == 0
                                                                      ? 'Today'
                                                                      : 'Overdue',
                                                              style: theme.textTheme.bodySmall?.copyWith(
                                                                color: topGoals[i].daysRemaining != null && topGoals[i].daysRemaining! < 0
                                                                    ? Colors.red
                                                                    : theme.colorScheme.onSurface.withOpacity(0.6),
                                                                fontSize: 10,
                                                                fontWeight: FontWeight.w500,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  );
                },
              ),
              
              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      QuickActions(
                        onAddTransaction: () => _navigateToAddTransaction(context),
                        onViewAllTransactions: () => _navigateToTransactions(context),
                      ),
                      const SizedBox(height: 12),
                      // Recurring Transactions Button
                      Card(
                        elevation: 2,
                        child: InkWell(
                          onTap: () => _navigateToRecurringTransactions(context),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.tertiary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.repeat,
                                    color: theme.colorScheme.tertiary,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Recurring Transactions',
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Manage bills and paychecks',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Quick Add Subscriptions Button
                      Card(
                        elevation: 2,
                        child: InkWell(
                          onTap: () => _showQuickAddSubscriptions(context),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.secondary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.bolt,
                                    color: theme.colorScheme.secondary,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Quick Add Subscriptions',
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Add common subscriptions quickly',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Category Budgets Button
                      Card(
                        elevation: 2,
                        child: InkWell(
                          onTap: () => _navigateToCategoryBudgets(context),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.account_balance_wallet,
                                    color: theme.colorScheme.primary,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Category Budgets',
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Set spending limits by category',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Savings Goals Button
                      Card(
                        elevation: 2,
                        child: InkWell(
                          onTap: () => _navigateToSavingsGoals(context),
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.savings,
                                    color: Colors.green,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Savings Goals',
                                        style: theme.textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Track your savings progress',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: theme.colorScheme.onSurface.withOpacity(0.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Budget Warnings Widget
              Consumer2<CategoryBudgetProvider, BudgetProvider>(
                builder: (context, categoryBudgetProvider, budgetProvider, child) {
                  // Update spending whenever transactions change
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    categoryBudgetProvider.updateSpending(budgetProvider.transactions);
                  });
                  
                  return const SliverToBoxAdapter(
                    child: BudgetWarningsWidget(),
                  );
                },
              ),
              
              // Recent Transactions Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Transactions',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () => _navigateToTransactions(context),
                        child: Text(
                          'View All',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Recent Transactions List
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: RecentTransactions(
                    transactions: budgetProvider.recentTransactions,
                    showAsHours: showAsHours,
                    hourlyWage: hourlyWage,
                  ),
                ),
              ),
              
              // Display Mode Toggle (moved to bottom)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                  child: Card(
                    elevation: 2,
                    child: ListTile(
                      title: const Text('Show amounts in hours'),
                      subtitle: Text(
                        hasValidWage
                            ? 'Hourly wage: \$${hourlyWage.toStringAsFixed(2)}/hr'
                            : 'Set your hourly wage in your profile to enable this view.',
                      ),
                      trailing: Switch(
                        value: showAsHours,
                        onChanged: hasValidWage
                            ? (value) {
                                setState(() => _showAsHours = value);
                              }
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
              
              // Bottom padding
              const SliverToBoxAdapter(
                child: SizedBox(height: 24),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAddTransaction(context),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Add Transaction'),
        elevation: 4,
      ),
    );
  }

  void _navigateToAddTransaction(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTransactionScreen(),
      ),
    );
  }

  void _navigateToTransactions(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TransactionsScreen(),
      ),
    );
  }

  void _navigateToAnalytics(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AnalyticsScreen(),
      ),
    );
  }

  void _navigateToAuth(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AuthScreen(),
      ),
    );
  }

  void _navigateToProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const UserProfileScreen(),
      ),
    );
  }

  void _navigateToRecurringTransactions(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const RecurringTransactionsScreen(),
      ),
    );
  }

  void _navigateToCategoryBudgets(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CategoryBudgetsScreen(),
      ),
    );
  }

  void _navigateToSavingsGoals(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SavingsGoalsScreen(),
      ),
    );
  }

  void _showQuickAddSubscriptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const QuickAddSubscriptionSheet(),
    );
  }
} 