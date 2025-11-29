import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budgeting_app/models/category_budget.dart';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;

class CategoryBudgetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get userId => _auth.currentUser?.uid;
  bool get isAuthenticated => _auth.currentUser != null;

  // Add or update category budget for a specific month
  Future<bool> addCategoryBudget(CategoryBudget budget) async {
    if (!isAuthenticated) {
      debugPrint('User not authenticated');
      return false;
    }
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('category_budgets')
          .doc(budget.id)
          .set(budget.toMap());
      return true;
    } catch (e) {
      debugPrint('Error adding category budget: $e');
      return false;
    }
  }

  // Get category budgets for a specific month
  Future<List<CategoryBudget>> getCategoryBudgets(int year, int month) async {
    if (!isAuthenticated) {
      return [];
    }
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('category_budgets')
          .where('year', isEqualTo: year)
          .where('month', isEqualTo: month)
          .get();
      
      return querySnapshot.docs
          .map((doc) => CategoryBudget.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error getting category budgets: $e');
      return [];
    }
  }

  // Get category budget configs (default recurring limits)
  Future<List<CategoryBudgetConfig>> getCategoryBudgetConfigs() async {
    if (!isAuthenticated) {
      return [];
    }
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('category_budget_configs')
          .where('isActive', isEqualTo: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => CategoryBudgetConfig.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error getting category budget configs: $e');
      return [];
    }
  }

  // Update or create budget config
  Future<bool> updateCategoryBudgetConfig(CategoryBudgetConfig config) async {
    if (!isAuthenticated) {
      debugPrint('User not authenticated');
      return false;
    }
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('category_budget_configs')
          .doc(config.id)
          .set(config.toMap(), SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('Error updating category budget config: $e');
      return false;
    }
  }

  // Calculate current month spending for a category
  double getCurrentMonthSpending(
    budget_transaction.TransactionCategory category,
    List<budget_transaction.Transaction> transactions,
  ) {
    final now = DateTime.now();
    return transactions
        .where((t) =>
            t.type == budget_transaction.TransactionType.expense &&
            t.category == category &&
            t.date.year == now.year &&
            t.date.month == now.month)
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // Get remaining budget for a category
  double getRemainingBudget(
    CategoryBudget budget,
    List<budget_transaction.Transaction> transactions,
  ) {
    final spent = getCurrentMonthSpending(budget.category, transactions);
    return budget.monthlyLimit - spent;
  }

  // Delete category budget
  Future<bool> deleteCategoryBudget(String budgetId) async {
    if (!isAuthenticated) {
      debugPrint('User not authenticated');
      return false;
    }
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('category_budgets')
          .doc(budgetId)
          .delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting category budget: $e');
      return false;
    }
  }
}

