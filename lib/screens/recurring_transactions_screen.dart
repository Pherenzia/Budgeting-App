import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/models/recurring_transaction.dart';
import 'package:budgeting_app/models/transaction.dart';
import 'package:budgeting_app/providers/recurring_transaction_provider.dart';
import 'package:budgeting_app/screens/add_recurring_transaction_screen.dart';
import 'package:budgeting_app/widgets/quick_add_subscription_sheet.dart';

class RecurringTransactionsScreen extends StatefulWidget {
  const RecurringTransactionsScreen({super.key});

  @override
  State<RecurringTransactionsScreen> createState() =>
      _RecurringTransactionsScreenState();
}

class _RecurringTransactionsScreenState
    extends State<RecurringTransactionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RecurringTransactionProvider>().loadRecurringTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recurring Transactions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToAdd(context),
            tooltip: 'Add Recurring Transaction',
          ),
        ],
      ),
      body: Consumer<RecurringTransactionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.recurringTransactions.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.recurringTransactions.isEmpty) {
            return _buildEmptyState(context);
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadRecurringTransactions(),
            child: ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: provider.recurringTransactions.length,
              itemBuilder: (context, index) {
                final recurring = provider.recurringTransactions[index];
                return _buildRecurringTransactionCard(context, recurring, currencyFormat);
              },
            ),
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            onPressed: () => _showQuickAddSheet(context),
            icon: const Icon(Icons.bolt),
            label: const Text('Quick Add'),
            backgroundColor: Theme.of(context).colorScheme.secondary,
            heroTag: 'quick_add',
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            onPressed: () => _navigateToAdd(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Recurring'),
            heroTag: 'add_recurring',
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.repeat,
              size: 64,
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No Recurring Transactions',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add recurring income or expenses like paychecks or bills',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _navigateToAdd(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Recurring Transaction'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecurringTransactionCard(
    BuildContext context,
    RecurringTransaction recurring,
    NumberFormat currencyFormat,
  ) {
    final theme = Theme.of(context);
    final isIncome = recurring.type == TransactionType.income;
    final nextDate = recurring.getNextOccurrenceDate();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isIncome
              ? theme.colorScheme.primary.withOpacity(0.1)
              : theme.colorScheme.error.withOpacity(0.1),
          child: Icon(
            Transaction.getCategoryIcon(recurring.category, type: recurring.type),
            color: isIncome ? theme.colorScheme.primary : theme.colorScheme.error,
          ),
        ),
        title: Text(
          recurring.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: recurring.isActive ? null : TextDecoration.lineThrough,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              recurring.getRecurrenceDescription(),
              style: theme.textTheme.bodySmall,
            ),
            if (nextDate != null) ...[
              const SizedBox(height: 2),
              Text(
                'Next: ${DateFormat('MMM dd, yyyy').format(nextDate)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ] else if (!recurring.isActive) ...[
              const SizedBox(height: 2),
              Text(
                'Inactive',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              currencyFormat.format(recurring.amount),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: isIncome
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error,
              ),
            ),
            Switch(
              value: recurring.isActive,
              onChanged: (value) {
                context
                    .read<RecurringTransactionProvider>()
                    .toggleActiveStatus(recurring.id);
              },
            ),
          ],
        ),
        isThreeLine: true,
        onTap: () => _navigateToEdit(context, recurring),
        onLongPress: () => _showDeleteDialog(context, recurring),
      ),
    );
  }

  void _showQuickAddSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const QuickAddSubscriptionSheet(),
    ).then((_) {
      context.read<RecurringTransactionProvider>().loadRecurringTransactions();
    });
  }

  void _navigateToAdd(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddRecurringTransactionScreen(),
      ),
    ).then((_) {
      context.read<RecurringTransactionProvider>().loadRecurringTransactions();
    });
  }

  void _navigateToEdit(BuildContext context, RecurringTransaction recurring) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddRecurringTransactionScreen(
          recurringTransaction: recurring,
        ),
      ),
    ).then((_) {
      context.read<RecurringTransactionProvider>().loadRecurringTransactions();
    });
  }

  void _showDeleteDialog(BuildContext context, RecurringTransaction recurring) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Recurring Transaction'),
        content: Text(
          'Are you sure you want to delete "${recurring.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context
                  .read<RecurringTransactionProvider>()
                  .deleteRecurringTransaction(recurring.id);

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Recurring transaction deleted'
                          : 'Failed to delete recurring transaction',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

