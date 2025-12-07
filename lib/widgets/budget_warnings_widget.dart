import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/providers/category_budget_provider.dart';
import 'package:budgeting_app/providers/budget_provider.dart';
import 'package:budgeting_app/models/transaction.dart';
import 'package:budgeting_app/widgets/budget_limit_indicator.dart';
import 'package:budgeting_app/screens/category_budgets_screen.dart';

/// Widget that displays budget warnings for categories approaching or over budget
class BudgetWarningsWidget extends StatelessWidget {
  final int maxWarnings; // Maximum number of warnings to show
  
  const BudgetWarningsWidget({
    super.key,
    this.maxWarnings = 3,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    
    return Consumer2<CategoryBudgetProvider, BudgetProvider>(
      builder: (context, categoryBudgetProvider, budgetProvider, child) {
        // Update spending whenever transactions change
        WidgetsBinding.instance.addPostFrameCallback((_) {
          categoryBudgetProvider.updateSpending(budgetProvider.transactions);
        });
        
        // Get all expense categories with budgets
        final expenseCategories = Transaction.getExpenseCategories();
        final warnings = <_BudgetWarning>[];
        
        for (var category in expenseCategories) {
          final budget = categoryBudgetProvider.getBudgetLimit(category);
          if (budget > 0) {
            final spending = categoryBudgetProvider.getCurrentSpending(category);
            final progress = categoryBudgetProvider.getBudgetProgress(category);
            final isOverBudget = categoryBudgetProvider.isOverBudget(category);
            
            // Show warnings for categories at 80% or over
            if (progress >= 80 || isOverBudget) {
              warnings.add(_BudgetWarning(
                category: category,
                progress: progress,
                spending: spending,
                budget: budget,
                isOverBudget: isOverBudget,
              ));
            }
          }
        }
        
        // Sort by progress (highest first)
        warnings.sort((a, b) => b.progress.compareTo(a.progress));
        
        // Limit to maxWarnings
        final displayWarnings = warnings.take(maxWarnings).toList();
        
        if (displayWarnings.isEmpty) {
          return const SizedBox.shrink();
        }
        
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CategoryBudgetsScreen(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: warnings.any((w) => w.isOverBudget)
                            ? Colors.red
                            : Colors.orange,
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Budget Warnings',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (warnings.length > maxWarnings)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '+${warnings.length - maxWarnings}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onErrorContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: theme.colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...displayWarnings.map((warning) => Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _buildWarningItem(
                          context,
                          warning,
                          currencyFormat,
                          theme,
                        ),
                      )),
                  if (warnings.length > maxWarnings)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        'Tap to view all ${warnings.length} warnings',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWarningItem(
    BuildContext context,
    _BudgetWarning warning,
    NumberFormat currencyFormat,
    ThemeData theme,
  ) {
    return Row(
      children: [
        // Category icon
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Transaction.getCategoryIcon(warning.category),
            color: theme.colorScheme.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        // Category name and details
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Transaction.getCategoryName(warning.category),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    '${currencyFormat.format(warning.spending)} / ${currencyFormat.format(warning.budget)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(width: 8),
                  BudgetLimitIndicator(
                    progressPercentage: warning.progress,
                  ),
                ],
              ),
            ],
          ),
        ),
        // Progress indicator
        SizedBox(
          width: 60,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (warning.progress / 100).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: theme.colorScheme.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(
                warning.isOverBudget
                    ? Colors.red
                    : warning.progress >= 90
                        ? Colors.orange
                        : Colors.amber,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BudgetWarning {
  final TransactionCategory category;
  final double progress;
  final double spending;
  final double budget;
  final bool isOverBudget;

  _BudgetWarning({
    required this.category,
    required this.progress,
    required this.spending,
    required this.budget,
    required this.isOverBudget,
  });
}


