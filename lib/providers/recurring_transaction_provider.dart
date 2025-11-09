import 'package:flutter/foundation.dart';
import 'package:budgeting_app/models/recurring_transaction.dart';
import 'package:budgeting_app/services/recurring_transaction_service.dart';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;

class RecurringTransactionProvider with ChangeNotifier {
  final RecurringTransactionService _service = RecurringTransactionService();

  List<RecurringTransaction> _recurringTransactions = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<RecurringTransaction> get recurringTransactions => _recurringTransactions;
  List<RecurringTransaction> get activeRecurringTransactions =>
      _recurringTransactions.where((rt) => rt.isActive).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _service.isAuthenticated;

  // Load all recurring transactions
  Future<void> loadRecurringTransactions() async {
    _setLoading(true);
    _error = null;

    try {
      _recurringTransactions = await _service.getRecurringTransactions();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load recurring transactions: ${e.toString()}';
      debugPrint('Error loading recurring transactions: $e');
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Add recurring transaction
  Future<bool> addRecurringTransaction(RecurringTransaction recurringTransaction) async {
    if (!isAuthenticated) {
      _error = 'Please sign in to save recurring transactions.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _error = null;

    try {
      final success = await _service.addRecurringTransaction(recurringTransaction);
      if (success) {
        await loadRecurringTransactions();
      } else {
        _error = 'Failed to add recurring transaction';
      }
      return success;
    } catch (e) {
      _error = 'Error adding recurring transaction: ${e.toString()}';
      debugPrint('Error adding recurring transaction: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update recurring transaction
  Future<bool> updateRecurringTransaction(RecurringTransaction recurringTransaction) async {
    if (!isAuthenticated) {
      _error = 'Please sign in to save recurring transactions.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _error = null;

    try {
      final success = await _service.updateRecurringTransaction(recurringTransaction);
      if (success) {
        await loadRecurringTransactions();
      } else {
        _error = 'Failed to update recurring transaction';
      }
      return success;
    } catch (e) {
      _error = 'Error updating recurring transaction: ${e.toString()}';
      debugPrint('Error updating recurring transaction: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Delete recurring transaction
  Future<bool> deleteRecurringTransaction(String id) async {
    if (!isAuthenticated) {
      _error = 'Please sign in to manage recurring transactions.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _error = null;

    try {
      final success = await _service.deleteRecurringTransaction(id);
      if (success) {
        await loadRecurringTransactions();
      } else {
        _error = 'Failed to delete recurring transaction';
      }
      return success;
    } catch (e) {
      _error = 'Error deleting recurring transaction: ${e.toString()}';
      debugPrint('Error deleting recurring transaction: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Toggle active status
  Future<bool> toggleActiveStatus(String id) async {
    final recurring = _recurringTransactions.firstWhere((rt) => rt.id == id);
    return await updateRecurringTransaction(recurring.copyWith(isActive: !recurring.isActive));
  }

  // Process recurring transactions and return new transactions to create
  Future<List<budget_transaction.Transaction>> processRecurringTransactions() async {
    try {
      return await _service.processRecurringTransactions();
    } catch (e) {
      debugPrint('Error processing recurring transactions: $e');
      return [];
    }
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

