import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/providers/budget_provider.dart';
import 'package:budgeting_app/widgets/expense_pie_chart.dart';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;
import 'package:budgeting_app/screens/category_transactions_screen.dart';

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
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Spending'),
            Tab(text: 'Trends'),
          ],
        ),
      ),
      body: Consumer<BudgetProvider>(
        builder: (context, budgetProvider, child) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildOverviewTab(context, budgetProvider),
              _buildSpendingTab(context, budgetProvider),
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

  Widget _buildSpendingTab(BuildContext context, BudgetProvider budgetProvider) {
    final theme = Theme.of(context);
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
    
    // Generate sample weekly data (in a real app, you'd get this from the database)
    final weeklyData = List.generate(7, (index) {
      final date = DateTime.now().subtract(Duration(days: 6 - index));
      return {
        'date': date,
        'income': (index + 1) * 100.0, // Sample data
        'expenses': (index + 1) * 80.0, // Sample data
      };
    });
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Weekly Trend',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                                                 getTitlesWidget: (value, meta) {
                           if (value.toInt() >= 0 && value.toInt() < weeklyData.length) {
                             return Text(
                               DateFormat('E').format(weeklyData[value.toInt()]['date'] as DateTime),
                               style: theme.textTheme.bodySmall,
                             );
                           }
                           return const Text('');
                         },
                      ),
                    ),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                                         LineChartBarData(
                       spots: weeklyData.asMap().entries.map((entry) {
                         return FlSpot(entry.key.toDouble(), entry.value['income'] as double);
                       }).toList(),
                       isCurved: true,
                       color: theme.colorScheme.primary,
                       barWidth: 3,
                       dotData: FlDotData(show: false),
                     ),
                     LineChartBarData(
                       spots: weeklyData.asMap().entries.map((entry) {
                         return FlSpot(entry.key.toDouble(), entry.value['expenses'] as double);
                       }).toList(),
                       isCurved: true,
                       color: theme.colorScheme.error,
                       barWidth: 3,
                       dotData: FlDotData(show: false),
                     ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(context, 'Income', theme.colorScheme.primary),
                const SizedBox(width: 24),
                _buildLegendItem(context, 'Expenses', theme.colorScheme.error),
              ],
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