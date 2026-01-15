import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;
import 'package:budgeting_app/services/encryption_service.dart';

class CloudDatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final EncryptionService _encryptionService = EncryptionService();
  
  // Fields to encrypt in transactions
  static const List<String> _encryptedTransactionFields = [
    'title',
    'note',
    'amount',
  ];

  // Get user ID
  String? get userId => _auth.currentUser?.uid;

  // Check if user is authenticated
  bool get isAuthenticated => _auth.currentUser != null;

  // Add transaction to cloud
  Future<void> addTransaction(budget_transaction.Transaction transaction) async {
    if (!isAuthenticated) return;

    try {
      // Convert transaction to map
      final data = {
        'id': transaction.id,
        'title': transaction.title,
        'amount': transaction.amount,
        'type': transaction.type.index,
        'category': transaction.category.index,
        'date': transaction.date.toIso8601String(),
        'note': transaction.note,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      // Encrypt sensitive fields if encryption is initialized
      final encryptedData = _encryptionService.isInitialized
          ? _encryptionService.encryptMap(data, _encryptedTransactionFields)
          : data;
      
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .doc(transaction.id)
          .set(encryptedData);
    } catch (e) {
      debugPrint('Error adding transaction to cloud: $e');
    }
  }

  // Update transaction in cloud
  Future<void> updateTransaction(budget_transaction.Transaction transaction) async {
    if (!isAuthenticated) return;

    try {
      // Convert transaction to map
      final data = {
        'title': transaction.title,
        'amount': transaction.amount,
        'type': transaction.type.index,
        'category': transaction.category.index,
        'date': transaction.date.toIso8601String(),
        'note': transaction.note,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      // Encrypt sensitive fields if encryption is initialized
      final encryptedData = _encryptionService.isInitialized
          ? _encryptionService.encryptMap(data, _encryptedTransactionFields)
          : data;
      
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .doc(transaction.id)
          .update(encryptedData);
    } catch (e) {
      debugPrint('Error updating transaction in cloud: $e');
    }
  }

  // Delete transaction from cloud
  Future<void> deleteTransaction(String transactionId) async {
    if (!isAuthenticated) return;

    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .doc(transactionId)
          .delete();
    } catch (e) {
      debugPrint('Error deleting transaction from cloud: $e');
    }
  }

  // Get all transactions from cloud
  Future<List<budget_transaction.Transaction>> getTransactions() async {
    if (!isAuthenticated) return [];

    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .orderBy('date', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        
        // Decrypt data if encrypted
        final decryptedData = _encryptionService.isInitialized
            ? _encryptionService.decryptMap(data)
            : data;
        
        return budget_transaction.Transaction(
          id: decryptedData['id'],
          title: decryptedData['title'] ?? '',
          amount: (decryptedData['amount'] is String)
              ? _encryptionService.decryptNumber(decryptedData['amount'])
              : (decryptedData['amount'] as num).toDouble(),
          type: budget_transaction.TransactionType.values[decryptedData['type']],
          category: budget_transaction.TransactionCategory.values[decryptedData['category']],
          date: DateTime.parse(decryptedData['date']),
          note: decryptedData['note'],
        );
      }).toList();
    } catch (e) {
      debugPrint('Error getting transactions from cloud: $e');
      return [];
    }
  }

  // Sync local data to cloud
  Future<void> syncToCloud(List<budget_transaction.Transaction> transactions) async {
    if (!isAuthenticated) return;

    try {
      // Clear existing cloud data
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .get();

      final batch = _firestore.batch();
      for (var doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // Add all local transactions to cloud
      for (var transaction in transactions) {
        await addTransaction(transaction);
      }
    } catch (e) {
      debugPrint('Error syncing to cloud: $e');
    }
  }

  // Sync cloud data to local
  Future<List<budget_transaction.Transaction>> syncFromCloud() async {
    if (!isAuthenticated) return [];

    try {
      return await getTransactions();
    } catch (e) {
      debugPrint('Error syncing from cloud: $e');
      return [];
    }
  }

  // Get last sync timestamp
  Future<DateTime?> getLastSyncTimestamp() async {
    if (!isAuthenticated) return null;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('metadata')
          .doc('sync')
          .get();

      if (doc.exists && doc.data()?['lastSync'] != null) {
        return (doc.data()!['lastSync'] as Timestamp).toDate();
      }
      return null;
    } catch (e) {
      debugPrint('Error getting last sync timestamp: $e');
      return null;
    }
  }

  // Update last sync timestamp
  Future<void> updateLastSyncTimestamp() async {
    if (!isAuthenticated) return;

    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('metadata')
          .doc('sync')
          .set({
        'lastSync': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error updating last sync timestamp: $e');
    }
  }

  // Get total income
  Future<double> getTotalIncome() async {
    try {
      final transactions = await getTransactions();
      double total = 0.0;
      for (var transaction in transactions) {
        if (transaction.type == budget_transaction.TransactionType.income) {
          total += transaction.amount;
        }
      }
      return total;
    } catch (e) {
      debugPrint('Error getting total income: $e');
      return 0.0;
    }
  }

  // Get total expenses
  Future<double> getTotalExpenses() async {
    try {
      final transactions = await getTransactions();
      double total = 0.0;
      for (var transaction in transactions) {
        if (transaction.type == budget_transaction.TransactionType.expense) {
          total += transaction.amount;
        }
      }
      return total;
    } catch (e) {
      debugPrint('Error getting total expenses: $e');
      return 0.0;
    }
  }

  // Get balance (income - expenses)
  Future<double> getBalance() async {
    try {
      final income = await getTotalIncome();
      final expenses = await getTotalExpenses();
      return income - expenses;
    } catch (e) {
      debugPrint('Error getting balance: $e');
      return 0.0;
    }
  }

  // Get expenses by category
  Future<Map<budget_transaction.TransactionCategory, double>> getExpensesByCategory() async {
    try {
      final transactions = await getTransactions();
      final expenseTransactions = transactions
          .where((t) => t.type == budget_transaction.TransactionType.expense)
          .toList();
      
      Map<budget_transaction.TransactionCategory, double> result = {};
      for (var transaction in expenseTransactions) {
        result[transaction.category] = (result[transaction.category] ?? 0.0) + transaction.amount;
      }
      return result;
    } catch (e) {
      debugPrint('Error getting expenses by category: $e');
      return {};
    }
  }

  // Stream transactions for real-time updates
  Stream<List<budget_transaction.Transaction>> watchTransactions() {
    if (!isAuthenticated) return Stream.value([]);

    try {
      return _firestore
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .orderBy('date', descending: true)
          .snapshots()
          .map((querySnapshot) {
        return querySnapshot.docs.map((doc) {
          final data = doc.data();
          
          // Decrypt data if encrypted
          final decryptedData = _encryptionService.isInitialized
              ? _encryptionService.decryptMap(data)
              : data;
          
          return budget_transaction.Transaction(
            id: decryptedData['id'],
            title: decryptedData['title'] ?? '',
            amount: (decryptedData['amount'] is String)
                ? _encryptionService.decryptNumber(decryptedData['amount'])
                : (decryptedData['amount'] as num).toDouble(),
            type: budget_transaction.TransactionType.values[decryptedData['type']],
            category: budget_transaction.TransactionCategory.values[decryptedData['category']],
            date: DateTime.parse(decryptedData['date']),
            note: decryptedData['note'],
          );
        }).toList();
      });
    } catch (e) {
      debugPrint('Error watching transactions: $e');
      return Stream.value([]);
    }
  }
} 