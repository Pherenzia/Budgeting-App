import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class BalanceCard extends StatelessWidget {
  final double balance;
  final double income;
  final double expenses;
  final bool showAsHours;
  final double? hourlyWage;

  const BalanceCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expenses,
    this.showAsHours = false,
    this.hourlyWage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPositive = balance >= 0;
    final canShowHours = showAsHours && hourlyWage != null && hourlyWage! > 0;

    return Card(
      elevation: 4,
      shadowColor: theme.colorScheme.shadow,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isPositive
                ? [
                    theme.colorScheme.primary.withOpacity(0.1),
                    theme.colorScheme.primary.withOpacity(0.05),
                  ]
                : [
                    theme.colorScheme.error.withOpacity(0.1),
                    theme.colorScheme.error.withOpacity(0.05),
                  ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Balance',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.7),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Icon(
                    isPositive ? Icons.trending_up : Icons.trending_down,
                    color: isPositive 
                        ? theme.colorScheme.primary 
                        : theme.colorScheme.error,
                    size: 20,
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Balance Amount
              Text(
                _formatValue(
                  balance.abs(),
                  canShowHours: canShowHours,
                ),
                style: theme.textTheme.displayLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.0,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Income and Expenses Row
              Row(
                children: [
                  // Income
                  Expanded(
                    child: _buildStatItem(
                      context,
                      icon: Icons.arrow_upward,
                      label: 'Income',
                      amount: income,
                      color: theme.colorScheme.primary,
                      isPositive: true,
                      canShowHours: canShowHours,
                    ),
                  ),
                  
                  // Divider
                  Container(
                    width: 1,
                    height: 40,
                    color: theme.colorScheme.outline.withOpacity(0.3),
                  ),
                  
                  // Expenses
                  Expanded(
                    child: _buildStatItem(
                      context,
                      icon: Icons.arrow_downward,
                      label: 'Expenses',
                      amount: expenses,
                      color: theme.colorScheme.error,
                      isPositive: false,
                      canShowHours: canShowHours,
                    ),
                  ),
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
    required IconData icon,
    required String label,
    required double amount,
    required Color color,
    required bool isPositive,
    required bool canShowHours,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: color,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _formatValue(
              amount,
              canShowHours: canShowHours,
            ),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatValue(
    double amount, {
    required bool canShowHours,
  }) {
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
}