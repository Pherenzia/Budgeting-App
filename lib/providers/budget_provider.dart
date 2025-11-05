import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;
import 'package:budgeting_app/services/cloud_database_service.dart';

class BudgetProvider with ChangeNotifier {
  final CloudDatabaseService _cloudDatabaseService = CloudDatabaseService();
  
  List<budget_transaction.Transaction> _transactions = [];
  double _totalIncome = 0.0;
  double _totalExpenses = 0.0;
  double _balance = 0.0;
  Map<budget_transaction.TransactionCategory, double> _expensesByCategory = {};
  bool _isLoading = false;
  bool _isSyncing = false;
  String? _currentUserId;

  // Getters
  List<budget_transaction.Transaction> get transactions => _transactions;
  double get totalIncome => _totalIncome;
  double get totalExpenses => _totalExpenses;
  double get balance => _balance;
  Map<budget_transaction.TransactionCategory, double> get expensesByCategory => _expensesByCategory;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;

  // Handle authentication state changes
  Future<void> handleAuthStateChange(User? user) async {
    final newUserId = user?.uid;
    
    // If user logged out (user is null) or different user logged in
    if (newUserId == null) {
      // User logged out - clear all data
      await clearAllData();
      _currentUserId = null;
    } else if (_currentUserId != newUserId) {
      // User logged in or switched accounts - load new data
      _currentUserId = newUserId;
      await initializeData();
    }
    // If same user, do nothing (data already loaded)
  }

  // Initialize data
  Future<void> initializeData() async {
    _setLoading(true);
    try {
      await _loadTransactions();
      await _calculateTotals();
      await _loadExpensesByCategory();
    } catch (e) {
      debugPrint('Error initializing data: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Add new transaction
  Future<void> addTransaction(budget_transaction.Transaction transaction) async {
    _setLoading(true);
    try {
      await _cloudDatabaseService.addTransaction(transaction);
      await _loadTransactions();
      await _calculateTotals();
      await _loadExpensesByCategory();
    } catch (e) {
      debugPrint('Error adding transaction: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Update transaction
  Future<void> updateTransaction(budget_transaction.Transaction transaction) async {
    _setLoading(true);
    try {
      await _cloudDatabaseService.updateTransaction(transaction);
      await _loadTransactions();
      await _calculateTotals();
      await _loadExpensesByCategory();
    } catch (e) {
      debugPrint('Error updating transaction: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Delete transaction
  Future<void> deleteTransaction(String id) async {
    _setLoading(true);
    try {
      await _cloudDatabaseService.deleteTransaction(id);
      await _loadTransactions();
      await _calculateTotals();
      await _loadExpensesByCategory();
    } catch (e) {
      debugPrint('Error deleting transaction: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Get transactions by date range
  Future<List<budget_transaction.Transaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final allTransactions = await _cloudDatabaseService.getTransactions();
      return allTransactions.where((t) {
        return t.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
               t.date.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();
    } catch (e) {
      debugPrint('Error getting transactions by date range: $e');
      return [];
    }
  }

  // Get transactions by type
  Future<List<budget_transaction.Transaction>> getTransactionsByType(budget_transaction.TransactionType type) async {
    try {
      final allTransactions = await _cloudDatabaseService.getTransactions();
      return allTransactions.where((t) => t.type == type).toList();
    } catch (e) {
      debugPrint('Error getting transactions by type: $e');
      return [];
    }
  }

  // Load all transactions
  Future<void> _loadTransactions() async {
    try {
      _transactions = await _cloudDatabaseService.getTransactions();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading transactions: $e');
    }
  }

  // Calculate totals
  Future<void> _calculateTotals() async {
    try {
      _totalIncome = await _cloudDatabaseService.getTotalIncome();
      _totalExpenses = await _cloudDatabaseService.getTotalExpenses();
      _balance = await _cloudDatabaseService.getBalance();
      notifyListeners();
    } catch (e) {
      debugPrint('Error calculating totals: $e');
    }
  }

  // Load expenses by category
  Future<void> _loadExpensesByCategory() async {
    try {
      _expensesByCategory = await _cloudDatabaseService.getExpensesByCategory();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading expenses by category: $e');
    }
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Get recent transactions (last 10)
  List<budget_transaction.Transaction> get recentTransactions {
    return _transactions.take(10).toList();
  }

  // Get monthly transactions
  List<budget_transaction.Transaction> getMonthlyTransactions(int year, int month) {
    return _transactions.where((transaction) {
      return transaction.date.year == year && transaction.date.month == month;
    }).toList();
  }

  // Get monthly income
  double getMonthlyIncome(int year, int month) {
    return getMonthlyTransactions(year, month)
        .where((t) => t.type == budget_transaction.TransactionType.income)
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // Get monthly expenses
  double getMonthlyExpenses(int year, int month) {
    return getMonthlyTransactions(year, month)
        .where((t) => t.type == budget_transaction.TransactionType.expense)
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // Get monthly balance
  double getMonthlyBalance(int year, int month) {
    return getMonthlyIncome(year, month) - getMonthlyExpenses(year, month);
  }

  // Clear all data (for testing or reset)
  Future<void> clearAllData() async {
    _setLoading(true);
    try {
      _transactions.clear();
      _totalIncome = 0.0;
      _totalExpenses = 0.0;
      _balance = 0.0;
      _expensesByCategory.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing data: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Get current user ID
  String? get currentUserId => _currentUserId;


} 