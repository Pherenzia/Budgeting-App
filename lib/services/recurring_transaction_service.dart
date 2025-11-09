import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budgeting_app/models/recurring_transaction.dart';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;

class RecurringTransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get user ID
  String? get userId => _auth.currentUser?.uid;

  // Check if user is authenticated
  bool get isAuthenticated => _auth.currentUser != null;

  // Add recurring transaction
  Future<bool> addRecurringTransaction(RecurringTransaction recurringTransaction) async {
    if (!isAuthenticated) {
      debugPrint('User not authenticated');
      return false;
    }

    try {
      final data = recurringTransaction.toMap();
      debugPrint('Adding recurring transaction with data: $data');
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('recurring_transactions')
          .doc(recurringTransaction.id)
          .set(data);
      return true;
    } catch (e) {
      debugPrint('Error adding recurring transaction: $e');
      debugPrint('Transaction data: ${recurringTransaction.toMap()}');
      return false;
    }
  }

  // Get all recurring transactions
  Future<List<RecurringTransaction>> getRecurringTransactions() async {
    if (!isAuthenticated) return [];

    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('recurring_transactions')
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => RecurringTransaction.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error getting recurring transactions: $e');
      return [];
    }
  }

  // Get active recurring transactions
  Future<List<RecurringTransaction>> getActiveRecurringTransactions() async {
    final all = await getRecurringTransactions();
    return all.where((rt) => rt.isActive).toList();
  }

  // Update recurring transaction
  Future<bool> updateRecurringTransaction(RecurringTransaction recurringTransaction) async {
    if (!isAuthenticated) {
      debugPrint('User not authenticated');
      return false;
    }

    try {
      final updated = recurringTransaction.copyWith(updatedAt: DateTime.now());
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('recurring_transactions')
          .doc(recurringTransaction.id)
          .set(updated.toMap(), SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('Error updating recurring transaction: $e');
      debugPrint('Transaction data: ${recurringTransaction.toMap()}');
      return false;
    }
  }

  // Delete recurring transaction
  Future<bool> deleteRecurringTransaction(String id) async {
    if (!isAuthenticated) return false;

    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('recurring_transactions')
          .doc(id)
          .delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting recurring transaction: $e');
      return false;
    }
  }

  // Process recurring transactions and create actual transactions
  Future<List<budget_transaction.Transaction>> processRecurringTransactions() async {
    if (!isAuthenticated) return [];

    final transactions = <budget_transaction.Transaction>[];
    final activeRecurring = await getActiveRecurringTransactions();

    for (var recurring in activeRecurring) {
      if (recurring.shouldCreateToday()) {
        final transaction = recurring.toTransaction();
        transactions.add(transaction);

        // Update last processed date
        await updateRecurringTransaction(
          recurring.copyWith(lastProcessedDate: DateTime.now()),
        );
      }
    }

    return transactions;
  }

  // Get recurring transaction by ID
  Future<RecurringTransaction?> getRecurringTransaction(String id) async {
    if (!isAuthenticated) return null;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('recurring_transactions')
          .doc(id)
          .get();

      if (!doc.exists) return null;
      return RecurringTransaction.fromMap(doc.data()!);
    } catch (e) {
      debugPrint('Error getting recurring transaction: $e');
      return null;
    }
  }
}

