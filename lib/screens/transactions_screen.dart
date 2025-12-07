import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/models/transaction.dart';
import 'package:budgeting_app/providers/budget_provider.dart';
import 'package:budgeting_app/screens/export_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _searchQuery = '';
  TransactionType? _filterType;
  TransactionCategory? _filterCategory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Transactions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ExportScreen(
                    transactions: _getFilteredTransactions(
                      context.read<BudgetProvider>().transactions,
                    ),
                  ),
                ),
              );
            },
            tooltip: 'Export',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Consumer<BudgetProvider>(
        builder: (context, budgetProvider, child) {
          final filteredTransactions = _getFilteredTransactions(budgetProvider.transactions);

          return Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search transactions...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),

              // Filter Chips
              if (_filterType != null || _filterCategory != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    children: [
                      if (_filterType != null)
                        Chip(
                          label: Text(_filterType == TransactionType.income ? 'Income' : 'Expense'),
                          onDeleted: () {
                            setState(() {
                              _filterType = null;
                            });
                          },
                        ),
                      if (_filterCategory != null) ...[
                        const SizedBox(width: 8),
                        Chip(
                          label: Text(Transaction.getCategoryName(_filterCategory!)),
                          onDeleted: () {
                            setState(() {
                              _filterCategory = null;
                            });
                          },
                        ),
                      ],
                    ],
                  ),
                ),

              // Transactions List
              Expanded(
                child: filteredTransactions.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.builder(
                        itemCount: filteredTransactions.length,
                        itemBuilder: (context, index) {
                          final transaction = filteredTransactions[index];
                          return _buildTransactionTile(context, transaction, budgetProvider);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Transaction> _getFilteredTransactions(List<Transaction> transactions) {
    return transactions.where((transaction) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final title = transaction.title.toLowerCase();
        final note = transaction.note?.toLowerCase() ?? '';
        final category = Transaction.getCategoryName(transaction.category).toLowerCase();
        
        if (!title.contains(query) && 
            !note.contains(query) && 
            !category.contains(query)) {
          return false;
        }
      }

      // Type filter
      if (_filterType != null && transaction.type != _filterType) {
        return false;
      }

      // Category filter
      if (_filterCategory != null && transaction.category != _filterCategory) {
        return false;
      }

      return true;
    }).toList();
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Theme.of(context).colorScheme.onBackground.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No transactions found',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onBackground.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(
    BuildContext context,
    Transaction transaction,
    BudgetProvider budgetProvider,
  ) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final dateFormat = DateFormat('MMM dd, yyyy');
    final isIncome = transaction.type == TransactionType.income;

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
        margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: (isIncome ? Colors.green : Colors.red).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Transaction.getCategoryIcon(transaction.category),
              color: isIncome ? Colors.green : Colors.red,
              size: 24,
            ),
          ),
          title: Text(
            transaction.title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                Transaction.getCategoryName(transaction.category),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                dateFormat.format(transaction.date),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onBackground.withOpacity(0.5),
                ),
              ),
              if (transaction.note != null && transaction.note!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  transaction.note!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onBackground.withOpacity(0.5),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
          trailing: Text(
            '${isIncome ? '+' : '-'}${currencyFormat.format(transaction.amount)}',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: isIncome ? Colors.green : Colors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
          onTap: () {
            _showTransactionDetails(context, transaction);
          },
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

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Transactions'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Type Filter
            DropdownButtonFormField<TransactionType?>(
              value: _filterType,
              decoration: const InputDecoration(
                labelText: 'Transaction Type',
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All Types'),
                ),
                ...TransactionType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type == TransactionType.income ? 'Income' : 'Expense'),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _filterType = value;
                });
              },
            ),
            const SizedBox(height: 16),
            // Category Filter
            DropdownButtonFormField<TransactionCategory?>(
              value: _filterCategory,
              decoration: const InputDecoration(
                labelText: 'Category',
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('All Categories'),
                ),
                ...TransactionCategory.values.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(Transaction.getCategoryName(category)),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _filterCategory = value;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _filterType = null;
                _filterCategory = null;
              });
              Navigator.pop(context);
            },
            child: const Text('Clear All'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showTransactionDetails(BuildContext context, Transaction transaction) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final dateFormat = DateFormat('MMM dd, yyyy');
    final isIncome = transaction.type == TransactionType.income;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(transaction.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Amount', '${isIncome ? '+' : '-'}${currencyFormat.format(transaction.amount)}'),
            _buildDetailRow('Type', isIncome ? 'Income' : 'Expense'),
            _buildDetailRow('Category', Transaction.getCategoryName(transaction.category)),
            _buildDetailRow('Date', dateFormat.format(transaction.date)),
            if (transaction.note != null && transaction.note!.isNotEmpty)
              _buildDetailRow('Note', transaction.note!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
} 