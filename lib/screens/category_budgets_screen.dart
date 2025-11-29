import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/models/category_budget.dart';
import 'package:budgeting_app/models/transaction.dart';
import 'package:budgeting_app/providers/category_budget_provider.dart';
import 'package:budgeting_app/providers/budget_provider.dart';
import 'package:budgeting_app/widgets/category_budget_card.dart';
import 'package:budgeting_app/screens/add_category_budget_screen.dart';

class CategoryBudgetsScreen extends StatefulWidget {
  const CategoryBudgetsScreen({super.key});

  @override
  State<CategoryBudgetsScreen> createState() => _CategoryBudgetsScreenState();
}

class _CategoryBudgetsScreenState extends State<CategoryBudgetsScreen> {
  late DateTime _selectedMonth;
  
  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final categoryBudgetProvider = context.read<CategoryBudgetProvider>();
    final budgetProvider = context.read<BudgetProvider>();
    
    categoryBudgetProvider.loadCategoryBudgets(
      _selectedMonth.year,
      _selectedMonth.month,
    );
    categoryBudgetProvider.updateSpending(budgetProvider.transactions);
    categoryBudgetProvider.loadBudgetConfigs();
  }

  Future<void> _selectMonth(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked != null && picked != _selectedMonth) {
      setState(() {
        _selectedMonth = DateTime(picked.year, picked.month);
      });
      final categoryBudgetProvider = context.read<CategoryBudgetProvider>();
      categoryBudgetProvider.loadCategoryBudgets(
        _selectedMonth.year,
        _selectedMonth.month,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final monthFormat = DateFormat('MMMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Category Budgets'),
        actions: [
          // Month selector
          TextButton.icon(
            onPressed: () => _selectMonth(context),
            icon: const Icon(Icons.calendar_today),
            label: Text(monthFormat.format(_selectedMonth)),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.onSurface,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer2<CategoryBudgetProvider, BudgetProvider>(
        builder: (context, categoryBudgetProvider, budgetProvider, child) {
          // Update spending whenever transactions change
          WidgetsBinding.instance.addPostFrameCallback((_) {
            categoryBudgetProvider.updateSpending(budgetProvider.transactions);
          });

          if (categoryBudgetProvider.isLoading && 
              categoryBudgetProvider.categoryBudgets.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // Get expense categories
          final expenseCategories = Transaction.getExpenseCategories();

          return RefreshIndicator(
            onRefresh: () async {
              await categoryBudgetProvider.loadCategoryBudgets(
                _selectedMonth.year,
                _selectedMonth.month,
              );
              categoryBudgetProvider.updateSpending(budgetProvider.transactions);
            },
            child: expenseCategories.isEmpty
                ? _buildEmptyState(context)
                : ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: expenseCategories.length,
                    itemBuilder: (context, index) {
                      final category = expenseCategories[index];
                      final budget = categoryBudgetProvider
                          .getBudgetForCategory(category);
                      final spending = categoryBudgetProvider
                          .getCurrentSpending(category);
                      final limit = categoryBudgetProvider
                          .getBudgetLimit(category);
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: CategoryBudgetCard(
                          category: category,
                          budget: budget,
                          currentSpending: spending,
                          budgetLimit: limit,
                          month: _selectedMonth,
                          onTap: () => _navigateToAddBudget(
                            context,
                            category,
                            budget,
                          ),
                        ),
                      );
                    },
                  ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddBudgetDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Budget'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 64,
            color: theme.colorScheme.onSurface.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No budgets set',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to create your first budget',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showAddBudgetDialog(BuildContext context) {
    final theme = Theme.of(context);
    final expenseCategories = Transaction.getExpenseCategories();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Category'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: expenseCategories.length,
            itemBuilder: (context, index) {
              final category = expenseCategories[index];
              return ListTile(
                leading: Icon(
                  Transaction.getCategoryIcon(category),
                  color: theme.colorScheme.primary,
                ),
                title: Text(Transaction.getCategoryName(category)),
                onTap: () {
                  Navigator.pop(context);
                  _navigateToAddBudget(context, category, null);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _navigateToAddBudget(
    BuildContext context,
    TransactionCategory category,
    CategoryBudget? existingBudget,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddCategoryBudgetScreen(
          category: category,
          existingBudget: existingBudget,
          month: _selectedMonth,
        ),
      ),
    ).then((_) => _loadData());
  }
}

