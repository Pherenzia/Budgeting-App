import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/models/transaction.dart';
import 'package:budgeting_app/providers/budget_provider.dart';

class RecentTransactions extends StatelessWidget {
  final List<Transaction> transactions;
  final bool showAsHours;
  final double? hourlyWage;

  const RecentTransactions({
    super.key,
    required this.transactions,
    this.showAsHours = false,
    this.hourlyWage,
  });

  @override
  Widget build(BuildContext context) {
    final canShowHours = showAsHours && hourlyWage != null && hourlyWage! > 0;

    if (transactions.isEmpty) {
      return _buildEmptyState(context);
    }

    return Column(
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final transaction = transactions[index];
            return _buildTransactionTile(
              context,
              transaction,
              canShowHours: canShowHours,
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No transactions yet',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first transaction to get started',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionTile(
    BuildContext context,
    Transaction transaction, {
    required bool canShowHours,
  }) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final dateFormat = DateFormat('MMM dd');
    final isIncome = transaction.type == TransactionType.income;
    final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);

    return Dismissible(
      key: Key(transaction.id),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16.0),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
        ),
      ),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) async {
        return await _confirmDelete(context, transaction);
      },
      onDismissed: (direction) {
        budgetProvider.deleteTransaction(transaction.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Transaction deleted'),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                budgetProvider.addTransaction(transaction);
              },
            ),
            backgroundColor: Colors.red,
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isIncome 
                ? theme.colorScheme.primary.withOpacity(0.1)
                : theme.colorScheme.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Transaction.getCategoryIcon(transaction.category),
            color: isIncome 
                ? theme.colorScheme.primary
                : theme.colorScheme.error,
            size: 24,
          ),
        ),
        title: Text(
          transaction.title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              Transaction.getCategoryName(transaction.category),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              dateFormat.format(transaction.date),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
            if (transaction.note != null && transaction.note!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                transaction.note!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatAmount(
                transaction.amount,
                isIncome: isIncome,
                currencyFormat: currencyFormat,
                canShowHours: canShowHours,
              ),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: isIncome 
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isIncome 
                    ? theme.colorScheme.primary.withOpacity(0.1)
                    : theme.colorScheme.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                isIncome ? 'Income' : 'Expense',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isIncome 
                      ? theme.colorScheme.primary
                      : theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, Transaction transaction) async {
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final isIncome = transaction.type == TransactionType.income;
    
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              transaction.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${isIncome ? '+' : '-'}${currencyFormat.format(transaction.amount)}',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: isIncome ? Colors.green : Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'This action cannot be undone. The budget will be updated immediately.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _formatAmount(
    double amount, {
    required bool isIncome,
    required NumberFormat currencyFormat,
    required bool canShowHours,
  }) {
    if (canShowHours) {
      if (hourlyWage == null || hourlyWage! <= 0) {
        return '--';
      }
      final signedHours = (isIncome ? 1 : -1) * (amount / hourlyWage!);
      final formatted = NumberFormat('#,##0.##').format(signedHours.abs());
      final sign = signedHours >= 0 ? '+' : '-';
      return '$sign$formatted hrs';
    }

    final formatted = currencyFormat.format(amount);
    return '${isIncome ? '+' : '-'}$formatted';
  }
}