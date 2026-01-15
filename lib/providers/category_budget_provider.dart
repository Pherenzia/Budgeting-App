import 'package:flutter/foundation.dart';
import 'package:budgeting_app/models/category_budget.dart';
import 'package:budgeting_app/services/category_budget_service.dart';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;

class CategoryBudgetProvider with ChangeNotifier {
  final CategoryBudgetService _service = CategoryBudgetService();
  
  List<CategoryBudget> _categoryBudgets = [];
  List<CategoryBudgetConfig> _budgetConfigs = [];
  Map<budget_transaction.TransactionCategory, double> _spendingByCategory = {};
  Map<budget_transaction.TransactionCategory, double> _budgetsByCategory = {};
  bool _isLoading = false;
  String? _error;

  List<CategoryBudget> get categoryBudgets => _categoryBudgets;
  List<CategoryBudgetConfig> get budgetConfigs => _budgetConfigs;
  Map<budget_transaction.TransactionCategory, double> get spendingByCategory => _spendingByCategory;
  Map<budget_transaction.TransactionCategory, double> get budgetsByCategory => _budgetsByCategory;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Load category budgets for current month
  Future<void> loadCategoryBudgets(int year, int month) async {
    _setLoading(true);
    _error = null;
    try {
      _categoryBudgets = await _service.getCategoryBudgets(year, month);
      _updateBudgetsMap();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load category budgets: ${e.toString()}';
      debugPrint('Error loading category budgets: $e');
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Load budget configs
  Future<void> loadBudgetConfigs() async {
    try {
      _budgetConfigs = await _service.getCategoryBudgetConfigs();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading budget configs: $e');
    }
  }

  // Update spending calculations based on transactions
  void updateSpending(List<budget_transaction.Transaction> transactions) {
    final now = DateTime.now();
    _spendingByCategory.clear();
    
    for (var transaction in transactions) {
      if (transaction.type == budget_transaction.TransactionType.expense &&
          transaction.date.year == now.year &&
          transaction.date.month == now.month) {
        _spendingByCategory[transaction.category] =
            (_spendingByCategory[transaction.category] ?? 0.0) +
            transaction.amount;
      }
    }
    notifyListeners();
  }

  // Get budget progress for a category (0-100)
  double getBudgetProgress(budget_transaction.TransactionCategory category) {
    final budget = _budgetsByCategory[category] ?? 0.0;
    final spent = _spendingByCategory[category] ?? 0.0;
    if (budget == 0.0) return 0.0;
    return (spent / budget) * 100;
  }

  // Check if over budget
  bool isOverBudget(budget_transaction.TransactionCategory category) {
    final budget = _budgetsByCategory[category] ?? 0.0;
    final spent = _spendingByCategory[category] ?? 0.0;
    return spent > budget;
  }

  // Get remaining budget
  double getRemainingBudget(budget_transaction.TransactionCategory category) {
    final budget = _budgetsByCategory[category] ?? 0.0;
    final spent = _spendingByCategory[category] ?? 0.0;
    return budget - spent;
  }

  // Get current spending for a category
  double getCurrentSpending(budget_transaction.TransactionCategory category) {
    return _spendingByCategory[category] ?? 0.0;
  }

  // Get budget limit for a category
  double getBudgetLimit(budget_transaction.TransactionCategory category) {
    return _budgetsByCategory[category] ?? 0.0;
  }

  // Get budget for a category (if exists)
  CategoryBudget? getBudgetForCategory(budget_transaction.TransactionCategory category) {
    try {
      return _categoryBudgets.firstWhere((b) => b.category == category);
    } catch (e) {
      return null;
    }
  }

  // Add or update category budget
  Future<bool> addCategoryBudget(CategoryBudget budget) async {
    _setLoading(true);
    _error = null;
    try {
      final success = await _service.addCategoryBudget(budget);
      if (success) {
        await loadCategoryBudgets(budget.year, budget.month);
      } else {
        _error = 'Failed to save category budget';
      }
      return success;
    } catch (e) {
      _error = 'Error adding category budget: ${e.toString()}';
      debugPrint('Error adding category budget: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update or create budget config
  Future<bool> updateCategoryBudgetConfig(CategoryBudgetConfig config) async {
    try {
      final success = await _service.updateCategoryBudgetConfig(config);
      if (success) {
        await loadBudgetConfigs();
      }
      return success;
    } catch (e) {
      debugPrint('Error updating category budget config: $e');
      return false;
    }
  }

  // Delete category budget
  Future<bool> deleteCategoryBudget(String budgetId) async {
    try {
      final budget = _categoryBudgets.firstWhere((b) => b.id == budgetId);
      final success = await _service.deleteCategoryBudget(budgetId);
      if (success) {
        await loadCategoryBudgets(budget.year, budget.month);
      }
      return success;
    } catch (e) {
      debugPrint('Error deleting category budget: $e');
      return false;
    }
  }

  void _updateBudgetsMap() {
    _budgetsByCategory.clear();
    for (var budget in _categoryBudgets) {
      _budgetsByCategory[budget.category] = budget.monthlyLimit;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Clear all data (on logout)
  void clearAllData() {
    _categoryBudgets = [];
    _budgetConfigs = [];
    _spendingByCategory = {};
    _budgetsByCategory = {};
    _error = null;
    notifyListeners();
  }
}






