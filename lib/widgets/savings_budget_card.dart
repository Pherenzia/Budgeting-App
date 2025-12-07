import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:budgeting_app/providers/budget_provider.dart';
import 'package:budgeting_app/providers/savings_budget_provider.dart';
import 'package:budgeting_app/screens/savings_budget_settings_screen.dart';

class SavingsBudgetCard extends StatelessWidget {
  final bool showAsHours;
  final double? hourlyWage;

  const SavingsBudgetCard({
    super.key,
    this.showAsHours = false,
    this.hourlyWage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final budgetProvider = context.watch<BudgetProvider>();
    final savingsProvider = context.watch<SavingsBudgetProvider>();
    
    final now = DateTime.now();
    final monthlyIncome = budgetProvider.getMonthlyIncome(now.year, now.month);
    final monthlyExpenses = budgetProvider.getMonthlyExpenses(now.year, now.month);
    final actualSavings = monthlyIncome - monthlyExpenses;
    
    final savingsBudget = savingsProvider.currentSavingsBudget;
    final target = savingsBudget?.monthlyTarget;
    
    if (target == null) {
      // No savings budget set - show option to set one
      return Card(
        elevation: 2,
        child: InkWell(
          onTap: () => _navigateToSavingsSettings(context),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Icon(
                  Icons.savings_outlined,
                  color: theme.colorScheme.primary,
                  size: 32,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Savings Budget',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Set a monthly savings target',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: theme.colorScheme.onSurface.withOpacity(0.4),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    // Calculate progress - handle negative savings
    final isNegative = actualSavings < 0;
    final isOnTrack = actualSavings >= target;
    
    // Progress calculation: if negative, show 0% (can't have negative progress)
    // Otherwise show percentage of target achieved
    final progress = isNegative 
        ? 0.0 
        : (target > 0 ? (actualSavings / target).clamp(0.0, 1.0) : 0.0);
    final percentage = (progress * 100).clamp(0.0, 100.0);
    
    // Remaining: how much more needed to reach target
    // If negative, show how much over budget (negative means overspending)
    final remaining = isNegative 
        ? (target - actualSavings) // This will be target + overspending amount
        : (target - actualSavings).clamp(0.0, double.infinity);
    
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: () => _navigateToSavingsSettings(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.savings,
                        color: theme.colorScheme.primary,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Savings Budget',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isNegative
                          ? Colors.red.withOpacity(0.1)
                          : isOnTrack
                              ? Colors.green.withOpacity(0.1)
                              : theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isNegative 
                          ? 'Over' 
                          : '${percentage.toStringAsFixed(0)}%',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: isNegative
                            ? Colors.red.shade700
                            : isOnTrack
                                ? Colors.green.shade700
                                : theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Progress Bar
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: isNegative
                      ? Colors.red.withOpacity(0.2)
                      : theme.colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isNegative
                        ? Colors.red
                        : isOnTrack
                            ? Colors.green
                            : theme.colorScheme.primary,
                  ),
                ),
              ),
              
              // Warning message if negative
              if (isNegative) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: Colors.red.shade700,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Spending exceeds income this month',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              
              const SizedBox(height: 12),
              
              // Stats Row
              Row(
                children: [
                  // Actual Savings
                  Expanded(
                    child: _buildStatItem(
                      context,
                      label: isNegative ? 'Overspent' : 'Saved',
                      amount: actualSavings,
                      color: isNegative 
                          ? Colors.red 
                          : isOnTrack 
                              ? Colors.green 
                              : theme.colorScheme.primary,
                      canShowHours: showAsHours,
                    ),
                  ),
                  
                  Container(
                    width: 1,
                    height: 40,
                    color: theme.colorScheme.outline.withOpacity(0.3),
                  ),
                  
                  // Target
                  Expanded(
                    child: _buildStatItem(
                      context,
                      label: 'Target',
                      amount: target,
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                      canShowHours: showAsHours,
                    ),
                  ),
                  
                  if (!isOnTrack) ...[
                    Container(
                      width: 1,
                      height: 40,
                      color: theme.colorScheme.outline.withOpacity(0.3),
                    ),
                    
                    // Remaining or Over Budget
                    Expanded(
                      child: _buildStatItem(
                        context,
                        label: isNegative ? 'Over Budget' : 'Remaining',
                        amount: remaining,
                        color: isNegative ? Colors.red : theme.colorScheme.error,
                        canShowHours: showAsHours,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required String label,
    required double amount,
    required Color color,
    required bool canShowHours,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _formatValue(amount, canShowHours: canShowHours),
            style: theme.textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatValue(double amount, {required bool canShowHours}) {
    if (canShowHours) {
      if (hourlyWage == null || hourlyWage! <= 0) {
        return '--';
      }
      final hours = amount / hourlyWage!;
      final formatted = NumberFormat('#,##0.##').format(hours);
      return '$formatted hrs';
    }

    final currencyFormat = NumberFormat.currency(symbol: '\$');
    return currencyFormat.format(amount);
  }

  void _navigateToSavingsSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SavingsBudgetSettingsScreen(),
      ),
    );
  }
}

