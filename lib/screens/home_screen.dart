import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:budgeting_app/providers/budget_provider.dart';
import 'package:budgeting_app/widgets/balance_card.dart';
import 'package:budgeting_app/widgets/quick_actions.dart';
import 'package:budgeting_app/widgets/recent_transactions.dart';
import 'package:budgeting_app/widgets/expense_pie_chart.dart';
import 'package:budgeting_app/screens/add_transaction_screen.dart';
import 'package:budgeting_app/screens/transactions_screen.dart';
import 'package:budgeting_app/screens/analytics_screen.dart';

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
  @override
  void initState() {
    super.initState();
    // Initialize data when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BudgetProvider>().initializeData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      body: Consumer<BudgetProvider>(
        builder: (context, budgetProvider, child) {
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
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    'Budget Tracker',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  centerTitle: true,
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
                  const SizedBox(width: 8),
                ],
              ),
              
              // Balance Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: BalanceCard(
                    balance: budgetProvider.balance,
                    income: budgetProvider.totalIncome,
                    expenses: budgetProvider.totalExpenses,
                  ),
                ),
              ),
              
              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: QuickActions(
                    onAddTransaction: () => _navigateToAddTransaction(context),
                    onViewAllTransactions: () => _navigateToTransactions(context),
                  ),
                ),
              ),
              
              // Expense Categories Chart
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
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
} 