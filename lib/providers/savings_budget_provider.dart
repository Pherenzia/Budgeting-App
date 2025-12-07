import 'package:flutter/foundation.dart';
import 'package:budgeting_app/models/savings_budget.dart';
import 'package:budgeting_app/services/savings_budget_service.dart';

class SavingsBudgetProvider with ChangeNotifier {
  final SavingsBudgetService _service = SavingsBudgetService();

  SavingsBudget? _currentSavingsBudget;
  SavingsBudgetConfig? _savingsBudgetConfig;
  bool _isLoading = false;
  String? _error;

  // Getters
  SavingsBudget? get currentSavingsBudget => _currentSavingsBudget;
  SavingsBudgetConfig? get savingsBudgetConfig => _savingsBudgetConfig;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _service.isAuthenticated;

  // Load savings budget for current month
  Future<void> loadSavingsBudget(int year, int month) async {
    _setLoading(true);
    _error = null;

    try {
      _currentSavingsBudget = await _service.getSavingsBudget(year, month);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load savings budget: ${e.toString()}';
      debugPrint('Error loading savings budget: $e');
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Load savings budget config
  Future<void> loadSavingsBudgetConfig() async {
    _setLoading(true);
    _error = null;

    try {
      _savingsBudgetConfig = await _service.getSavingsBudgetConfig();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load savings budget config: ${e.toString()}';
      debugPrint('Error loading savings budget config: $e');
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Add or update savings budget
  Future<bool> addSavingsBudget(SavingsBudget budget) async {
    if (!isAuthenticated) {
      _error = 'Please sign in to save savings budgets.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _error = null;

    try {
      final success = await _service.addSavingsBudget(budget);
      if (success) {
        await loadSavingsBudget(budget.year, budget.month);
      } else {
        _error = 'Failed to save savings budget';
      }
      return success;
    } catch (e) {
      _error = 'Error saving savings budget: ${e.toString()}';
      debugPrint('Error saving savings budget: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Add or update savings budget config
  Future<bool> addSavingsBudgetConfig(SavingsBudgetConfig config) async {
    if (!isAuthenticated) {
      _error = 'Please sign in to save savings budget settings.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _error = null;

    try {
      final success = await _service.addSavingsBudgetConfig(config);
      if (success) {
        await loadSavingsBudgetConfig();
      } else {
        _error = 'Failed to save savings budget config';
      }
      return success;
    } catch (e) {
      _error = 'Error saving savings budget config: ${e.toString()}';
      debugPrint('Error saving savings budget config: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Get savings budget for a specific month (with fallback to config)
  Future<SavingsBudget?> getSavingsBudgetForMonth(int year, int month) async {
    // First try to get the specific month's budget
    final budget = await _service.getSavingsBudget(year, month);
    if (budget != null) {
      return budget;
    }

    // If no specific budget, check if we have a config to create one from
    if (_savingsBudgetConfig == null) {
      await loadSavingsBudgetConfig();
    }

    if (_savingsBudgetConfig != null && _savingsBudgetConfig!.isActive) {
      // Create a budget from the config
      return SavingsBudget(
        monthlyTarget: _savingsBudgetConfig!.defaultMonthlyTarget,
        year: year,
        month: month,
      );
    }

    return null;
  }

  // Clear all data
  void clearAllData() {
    _currentSavingsBudget = null;
    _savingsBudgetConfig = null;
    _error = null;
    notifyListeners();
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}

