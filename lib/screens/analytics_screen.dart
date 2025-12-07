import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/providers/budget_provider.dart';
import 'package:budgeting_app/providers/category_budget_provider.dart';
import 'package:budgeting_app/widgets/expense_pie_chart.dart';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;
import 'package:budgeting_app/screens/category_transactions_screen.dart';
import 'package:budgeting_app/screens/export_screen.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ExportScreen(),
                ),
              );
            },
            tooltip: 'Export',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Spending'),
            Tab(text: 'Trends'),
          ],
        ),
      ),
      body: Consumer2<BudgetProvider, CategoryBudgetProvider>(
        builder: (context, budgetProvider, categoryBudgetProvider, child) {
          // Update spending whenever transactions change
          WidgetsBinding.instance.addPostFrameCallback((_) {
            categoryBudgetProvider.updateSpending(budgetProvider.transactions);
          });
          
          return TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(context, budgetProvider),
              _buildSpendingTab(context, budgetProvider, categoryBudgetProvider),
              _buildTrendsTab(context, budgetProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOverviewTab(BuildContext context, BudgetProvider budgetProvider) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary Cards
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  context,
                  'Total Income',
                  currencyFormat.format(budgetProvider.totalIncome),
                  Icons.trending_up,
                  theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  context,
                  'Total Expenses',
                  currencyFormat.format(budgetProvider.totalExpenses),
                  Icons.trending_down,
                  theme.colorScheme.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildSummaryCard(
            context,
            'Net Balance',
            currencyFormat.format(budgetProvider.balance),
            Icons.account_balance_wallet,
            budgetProvider.balance >= 0 ? theme.colorScheme.primary : theme.colorScheme.error,
          ),
          
          const SizedBox(height: 24),
          
          // Expense Categories Chart
          Text(
            'Expense Breakdown',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ExpensePieChart(
            expensesByCategory: budgetProvider.expensesByCategory,
            onCategoryTap: (category) => _navigateToCategoryTransactions(context, category),
          ),
          
          const SizedBox(height: 24),
          
          // Recent Activity
          Text(
            'Recent Activity',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildRecentActivityList(context, budgetProvider),
        ],
      ),
    );
  }

  Widget _buildSpendingTab(BuildContext context, BudgetProvider budgetProvider, CategoryBudgetProvider categoryBudgetProvider) {
    final theme = Theme.of(context);
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Budget vs Actual Comparison
          _buildBudgetVsActualSection(context, budgetProvider, categoryBudgetProvider),
          
          const SizedBox(height: 24),
          
          // Spending by Category
          Text(
            'Spending by Category',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildCategorySpendingList(context, budgetProvider),
          
          const SizedBox(height: 24),
          
          // Monthly Spending Chart
          Text(
            'Monthly Spending',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildMonthlySpendingChart(context, budgetProvider),
          
          const SizedBox(height: 24),
          
          // Spending Insights
          Text(
            'Spending Insights',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildSpendingInsights(context, budgetProvider),
        ],
      ),
    );
  }

  Widget _buildTrendsTab(BuildContext context, BudgetProvider budgetProvider) {
    final theme = Theme.of(context);
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Income vs Expenses Chart
          Text(
            'Income vs Expenses Trend',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildIncomeExpensesChart(context, budgetProvider),
          
          const SizedBox(height: 24),
          
          // Weekly Trend
          Text(
            'Weekly Trend',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildWeeklyTrendChart(context, budgetProvider),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, String amount, IconData icon, Color color) {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              amount,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivityList(BuildContext context, BudgetProvider budgetProvider) {
    final theme = Theme.of(context);
    final recentTransactions = budgetProvider.transactions.take(5).toList();
    
    if (recentTransactions.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              'No recent activity',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
        ),
      );
    }
    
    return Card(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: recentTransactions.length,
        itemBuilder: (context, index) {
          final transaction = recentTransactions[index];
          final isIncome = transaction.type == budget_transaction.TransactionType.income;
          
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: isIncome 
                  ? theme.colorScheme.primary.withOpacity(0.1)
                  : theme.colorScheme.error.withOpacity(0.1),
              child: Icon(
                budget_transaction.Transaction.getCategoryIcon(transaction.category),
                color: isIncome ? theme.colorScheme.primary : theme.colorScheme.error,
                size: 20,
              ),
            ),
            title: Text(
              transaction.title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: Text(
              budget_transaction.Transaction.getCategoryName(transaction.category),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            trailing: Text(
              '${isIncome ? '+' : '-'}${NumberFormat.currency(symbol: '\$').format(transaction.amount)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: isIncome ? theme.colorScheme.primary : theme.colorScheme.error,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategorySpendingList(BuildContext context, BudgetProvider budgetProvider) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final totalExpenses = budgetProvider.totalExpenses;
    final entries = budgetProvider.expensesByCategory.entries.toList();
    
    if (entries.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              'No spending data available',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
        ),
      );
    }
    
    // Sort by amount (highest first)
    entries.sort((a, b) => b.value.compareTo(a.value));
    
    return Card(
      child: ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          final percentage = totalExpenses > 0 ? (entry.value / totalExpenses) * 100 : 0.0;
          
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
              child: Icon(
                budget_transaction.Transaction.getCategoryIcon(entry.key),
                color: theme.colorScheme.primary,
                size: 20,
              ),
            ),
            title: Text(
              budget_transaction.Transaction.getCategoryName(entry.key),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            subtitle: LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: theme.colorScheme.surface,
              valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currencyFormat.format(entry.value),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${percentage.toStringAsFixed(1)}%',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
            onTap: () => _navigateToCategoryTransactions(context, entry.key),
          );
        },
      ),
    );
  }

  Widget _buildMonthlySpendingChart(BuildContext context, BudgetProvider budgetProvider) {
    final theme = Theme.of(context);
    final currentMonth = DateTime.now().month;
    final currentYear = DateTime.now().year;
    final monthlyExpenses = budgetProvider.getMonthlyExpenses(currentYear, currentMonth);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Current Month Spending',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: monthlyExpenses * 1.2,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            NumberFormat.currency(symbol: '\$').format(value),
                            style: theme.textTheme.bodySmall,
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(
                      x: 0,
                      barRods: [
                        BarChartRodData(
                          toY: monthlyExpenses,
                          color: theme.colorScheme.primary,
                          width: 40,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpendingInsights(BuildContext context, BudgetProvider budgetProvider) {
    final theme = Theme.of(context);
    final entries = budgetProvider.expensesByCategory.entries.toList();
    
    if (entries.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              'No spending insights available',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ),
        ),
      );
    }
    
    // Sort by amount (highest first)
    entries.sort((a, b) => b.value.compareTo(a.value));
    
    final highestCategory = entries.first;
    final lowestCategory = entries.last;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInsightItem(
              context,
              'Highest Spending Category',
              budget_transaction.Transaction.getCategoryName(highestCategory.key),
              NumberFormat.currency(symbol: '\$').format(highestCategory.value),
              Icons.trending_up,
              theme.colorScheme.error,
            ),
            const Divider(),
            _buildInsightItem(
              context,
              'Lowest Spending Category',
              budget_transaction.Transaction.getCategoryName(lowestCategory.key),
              NumberFormat.currency(symbol: '\$').format(lowestCategory.value),
              Icons.trending_down,
              theme.colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightItem(BuildContext context, String title, String category, String amount, IconData icon, Color color) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                Text(
                  category,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeExpensesChart(BuildContext context, BudgetProvider budgetProvider) {
    final theme = Theme.of(context);
    final monthlyIncome = budgetProvider.getMonthlyIncome(DateTime.now().year, DateTime.now().month);
    final monthlyExpenses = budgetProvider.getMonthlyExpenses(DateTime.now().year, DateTime.now().month);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'This Month',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (monthlyIncome > monthlyExpenses ? monthlyIncome : monthlyExpenses) * 1.2,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const labels = ['Income', 'Expenses'];
                          return Text(
                            labels[value.toInt()],
                            style: theme.textTheme.bodySmall,
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(
                      x: 0,
                      barRods: [
                        BarChartRodData(
                          toY: monthlyIncome,
                          color: theme.colorScheme.primary,
                          width: 40,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                    ),
                    BarChartGroupData(
                      x: 1,
                      barRods: [
                        BarChartRodData(
                          toY: monthlyExpenses,
                          color: theme.colorScheme.error,
                          width: 40,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyTrendChart(BuildContext context, BudgetProvider budgetProvider) {
    final theme = Theme.of(context);
    
    // Get expense categories
    final expenseCategories = budget_transaction.Transaction.getExpenseCategories();
    
    // Get transactions for the last 12 weeks
    final now = DateTime.now();
    final weeksToShow = 12;
    final weeks = <Map<String, dynamic>>[];
    
    // Calculate week start dates (Monday of each week)
    for (int i = weeksToShow - 1; i >= 0; i--) {
      final weekEnd = now.subtract(Duration(days: i * 7));
      // Get Monday of this week
      final daysFromMonday = weekEnd.weekday - 1;
      final weekStart = weekEnd.subtract(Duration(days: daysFromMonday));
      final weekEndDate = weekStart.add(const Duration(days: 6));
      
      weeks.add({
        'weekStart': weekStart,
        'weekEnd': weekEndDate,
        'weekIndex': weeksToShow - 1 - i,
      });
    }
    
    // Get all expense transactions
    final allTransactions = budgetProvider.transactions
        .where((t) => t.type == budget_transaction.TransactionType.expense)
        .toList();
    
    // Calculate spending per category per week
    final categorySpendingByWeek = <budget_transaction.TransactionCategory, List<double>>{};
    
    for (final category in expenseCategories) {
      categorySpendingByWeek[category] = List.filled(weeksToShow, 0.0);
    }
    
    for (final transaction in allTransactions) {
      // Find which week this transaction belongs to
      for (int i = 0; i < weeks.length; i++) {
        final week = weeks[i];
        final weekStart = week['weekStart'] as DateTime;
        final weekEnd = week['weekEnd'] as DateTime;
        
        if (transaction.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
            transaction.date.isBefore(weekEnd.add(const Duration(days: 1)))) {
          final currentSpending = categorySpendingByWeek[transaction.category] ?? List.filled(weeksToShow, 0.0);
          currentSpending[i] += transaction.amount;
          categorySpendingByWeek[transaction.category] = currentSpending;
          break;
        }
      }
    }
    
    // Filter out categories with no spending
    final categoriesWithSpending = categorySpendingByWeek.entries
        .where((entry) => entry.value.any((amount) => amount > 0))
        .toList();
    
    if (categoriesWithSpending.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              Icon(
                Icons.trending_up,
                size: 48,
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'No spending data',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add some expenses to see weekly trends by category',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    
    // Color palette for categories
    final colors = [
      theme.colorScheme.primary,
      theme.colorScheme.secondary,
      theme.colorScheme.error,
      theme.colorScheme.tertiary,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
    ];
    
    // Build line chart data for each category
    final lineBarsData = <LineChartBarData>[];
    for (int i = 0; i < categoriesWithSpending.length; i++) {
      final entry = categoriesWithSpending[i];
      final spending = entry.value;
      
      lineBarsData.add(
        LineChartBarData(
          spots: spending.asMap().entries.map((entry) {
            return FlSpot(entry.key.toDouble(), entry.value);
          }).toList(),
          isCurved: true,
          color: colors[i % colors.length],
          barWidth: 3,
          dotData: FlDotData(show: false),
          belowBarData: BarAreaData(show: false),
        ),
      );
    }
    
    // Find max value for y-axis scaling
    final maxValue = categorySpendingByWeek.values
        .expand((list) => list)
        .fold(0.0, (max, value) => value > max ? value : max);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Weekly Trend by Category',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: maxValue > 0 ? maxValue / 5 : 100,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: theme.colorScheme.outline.withOpacity(0.2),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final weekIndex = value.toInt();
                          if (weekIndex >= 0 && weekIndex < weeks.length) {
                            final week = weeks[weekIndex];
                            final weekStart = week['weekStart'] as DateTime;
                            final weekEnd = week['weekEnd'] as DateTime;
                            
                            // Format as "MMM d" - "MMM d" or just week number for compactness
                            if (weekIndex % 2 == 0 || weekIndex == weeks.length - 1) {
                              // Show date range for every other week and last week
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  '${DateFormat('MMM d').format(weekStart)}\n${DateFormat('MMM d').format(weekEnd)}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 10,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        interval: maxValue > 0 ? maxValue / 5 : 100,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(value),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 10,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border(
                      bottom: BorderSide(
                        color: theme.colorScheme.outline.withOpacity(0.3),
                        width: 1,
                      ),
                      left: BorderSide(
                        color: theme.colorScheme.outline.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                  ),
                  lineBarsData: lineBarsData,
                  minY: 0,
                  maxY: maxValue > 0 ? maxValue * 1.1 : 100, // Add 10% padding
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Legend - wrap if too many categories
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: categoriesWithSpending.asMap().entries.map((entry) {
                final index = entry.key;
                final categoryEntry = entry.value;
                return _buildLegendItem(
                  context,
                  budget_transaction.Transaction.getCategoryName(categoryEntry.key),
                  colors[index % colors.length],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, String label, Color color) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildBudgetVsActualSection(
    BuildContext context,
    BudgetProvider budgetProvider,
    CategoryBudgetProvider categoryBudgetProvider,
  ) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final expenseCategories = budget_transaction.Transaction.getExpenseCategories();
    
    // Get categories with budgets
    final budgetedCategories = expenseCategories.where((category) {
      return categoryBudgetProvider.getBudgetLimit(category) > 0;
    }).toList();
    
    if (budgetedCategories.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 48,
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
              const SizedBox(height: 8),
              Text(
                'No Budgets Set',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Set category budgets to see budget vs actual comparison',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Budget vs Actual',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: budgetedCategories.length,
            itemBuilder: (context, index) {
              final category = budgetedCategories[index];
              final budget = categoryBudgetProvider.getBudgetLimit(category);
              final actual = categoryBudgetProvider.getCurrentSpending(category);
              final variance = actual - budget;
              final variancePercent = budget > 0 ? (variance / budget) * 100 : 0.0;
              final isOverBudget = actual > budget;
              
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            budget_transaction.Transaction.getCategoryIcon(category),
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                budget_transaction.Transaction.getCategoryName(category),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    'Budget: ${currencyFormat.format(budget)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Actual: ${currencyFormat.format(actual)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: isOverBudget ? Colors.red : Colors.green,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isOverBudget
                                ? Colors.red.withOpacity(0.1)
                                : Colors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${variancePercent >= 0 ? '+' : ''}${variancePercent.toStringAsFixed(1)}%',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isOverBudget ? Colors.red : Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Progress bar showing budget vs actual
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: budget > 0 ? (actual / budget).clamp(0.0, 1.5) : 0.0,
                              minHeight: 8,
                              backgroundColor: theme.colorScheme.surfaceVariant,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isOverBudget
                                    ? Colors.red
                                    : (actual / budget) >= 0.9
                                        ? Colors.orange
                                        : (actual / budget) >= 0.8
                                            ? Colors.amber
                                            : Colors.green,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 80,
                          child: Text(
                            variance >= 0
                                ? '+${currencyFormat.format(variance.abs())}'
                                : '-${currencyFormat.format(variance.abs())}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isOverBudget ? Colors.red : Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                    if (index < budgetedCategories.length - 1)
                      const Divider(height: 24),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _navigateToCategoryTransactions(
    BuildContext context,
    budget_transaction.TransactionCategory category,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CategoryTransactionsScreen(category: category),
      ),
    );
  }
} 