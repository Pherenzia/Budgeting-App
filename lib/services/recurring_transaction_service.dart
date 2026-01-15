import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budgeting_app/models/recurring_transaction.dart';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;
import 'package:budgeting_app/services/encryption_service.dart';

class RecurringTransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final EncryptionService _encryptionService = EncryptionService();
  
  // Fields to encrypt in recurring transactions
  static const List<String> _encryptedRecurringFields = [
    'title',
    'amount',
    'note',
  ];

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
      // Encrypt sensitive fields if encryption is initialized
      final encryptedData = _encryptionService.isInitialized
          ? _encryptionService.encryptMap(data, _encryptedRecurringFields)
          : data;
      
      debugPrint('Adding recurring transaction with data: $encryptedData');
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('recurring_transactions')
          .doc(recurringTransaction.id)
          .set(encryptedData);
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

      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        // Decrypt data if encrypted
        final decryptedData = _encryptionService.isInitialized
            ? _encryptionService.decryptMap(data)
            : data;
        return RecurringTransaction.fromMap(decryptedData);
      }).toList();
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
      final data = updated.toMap();
      // Encrypt sensitive fields if encryption is initialized
      final encryptedData = _encryptionService.isInitialized
          ? _encryptionService.encryptMap(data, _encryptedRecurringFields)
          : data;
      
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('recurring_transactions')
          .doc(recurringTransaction.id)
          .set(encryptedData, SetOptions(merge: true));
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

  // Get all existing transactions to check for duplicates
  Future<List<budget_transaction.Transaction>> _getExistingTransactions() async {
    if (!isAuthenticated) return [];
    
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('transactions')
          .get();
      
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        // Decrypt data if encrypted (transactions are also encrypted)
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
      debugPrint('Error getting existing transactions: $e');
      return [];
    }
  }

  // Check if a transaction already exists for a recurring transaction on a specific date
  bool _transactionExists(
    List<budget_transaction.Transaction> existingTransactions,
    RecurringTransaction recurring,
    DateTime date,
  ) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    return existingTransactions.any((t) {
      final tDateOnly = DateTime(t.date.year, t.date.month, t.date.day);
      return tDateOnly.isAtSameMomentAs(dateOnly) &&
             t.title == recurring.title &&
             t.amount == recurring.amount &&
             t.type == recurring.type &&
             t.category == recurring.category;
    });
  }

  // Get all occurrence dates for a recurring transaction between start and end dates
  List<DateTime> _getOccurrenceDates(
    RecurringTransaction recurring,
    DateTime startDate,
    DateTime endDate,
  ) {
    final occurrences = <DateTime>[];
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    
    if (recurring.recurrenceType == RecurrenceType.daily) {
      // Daily recurrence: every X days
      // Find the first occurrence on or after start date
      final recurringStart = DateTime(
        recurring.startDate.year,
        recurring.startDate.month,
        recurring.startDate.day,
      );
      
      // Calculate days from recurring start to our start date
      int daysSinceStart = start.difference(recurringStart).inDays;
      
      // Find the next occurrence that's >= start date
      int occurrencesSinceStart = (daysSinceStart / recurring.recurrenceValue).floor();
      DateTime current = recurringStart.add(Duration(days: occurrencesSinceStart * recurring.recurrenceValue));
      
      // If current is before start, move to next occurrence
      if (current.isBefore(start)) {
        current = current.add(Duration(days: recurring.recurrenceValue));
      }
      
      // Add all occurrences up to and including end date
      while (!current.isAfter(end)) {
        occurrences.add(current);
        current = current.add(Duration(days: recurring.recurrenceValue));
      }
    } else {
      // Monthly recurrence: every Xth of the month
      // Start from the month of startDate
      int currentYear = start.year;
      int currentMonth = start.month;
      
      while (true) {
        // Handle cases where day doesn't exist in month (e.g., Feb 31)
        final maxDayInMonth = DateTime(currentYear, currentMonth + 1, 0).day;
        final targetDay = recurring.recurrenceValue > maxDayInMonth 
            ? maxDayInMonth 
            : recurring.recurrenceValue;
        
        final occurrenceDate = DateTime(currentYear, currentMonth, targetDay);
        
        // Only add if it's within our date range
        if (!occurrenceDate.isBefore(start) && !occurrenceDate.isAfter(end)) {
          occurrences.add(occurrenceDate);
        }
        
        // Stop if we've passed the end date
        if (occurrenceDate.isAfter(end)) break;
        
        // Move to next month
        if (currentMonth == 12) {
          currentYear++;
          currentMonth = 1;
        } else {
          currentMonth++;
        }
      }
    }
    
    return occurrences;
  }

  // Process recurring transactions and create actual transactions
  Future<List<budget_transaction.Transaction>> processRecurringTransactions() async {
    if (!isAuthenticated) return [];

    final transactions = <budget_transaction.Transaction>[];
    final activeRecurring = await getActiveRecurringTransactions();
    
    if (activeRecurring.isEmpty) return transactions;
    
    // Get all existing transactions to check for duplicates
    final existingTransactions = await _getExistingTransactions();
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (var recurring in activeRecurring) {
      if (!recurring.isActive) continue;
      
      // Get start date (normalized to date only)
      final startDate = DateTime(
        recurring.startDate.year,
        recurring.startDate.month,
        recurring.startDate.day,
      );
      
      // Check if start date is in the future
      if (startDate.isAfter(today)) continue;
      
      // Check if end date has passed
      if (recurring.endDate != null) {
        final endDate = DateTime(
          recurring.endDate!.year,
          recurring.endDate!.month,
          recurring.endDate!.day,
        );
        if (today.isAfter(endDate)) continue;
      }
      
      // Determine the start date for processing
      // If never processed, start from startDate. Otherwise, start from day after last processed
      final DateTime processStartDate;
      if (recurring.lastProcessedDate != null) {
        final lastProcessed = DateTime(
          recurring.lastProcessedDate!.year,
          recurring.lastProcessedDate!.month,
          recurring.lastProcessedDate!.day,
        );
        // Start from the day after last processed
        processStartDate = lastProcessed.add(const Duration(days: 1));
      } else {
        // Never processed - start from start date
        processStartDate = startDate;
      }
      
      // Only process if there are dates to process
      if (processStartDate.isAfter(today)) continue;
      
      // Get all occurrence dates between processStartDate and today (inclusive)
      final occurrenceDates = _getOccurrenceDates(recurring, processStartDate, today);
      
      // Track the last processed date for this recurring transaction
      final lastProcessedDate = recurring.lastProcessedDate != null
          ? DateTime(
              recurring.lastProcessedDate!.year,
              recurring.lastProcessedDate!.month,
              recurring.lastProcessedDate!.day,
            )
          : null;
      
      DateTime? latestProcessedDate = lastProcessedDate;
      
      // Create transactions for all missed occurrences that don't already exist
      for (var occurrenceDate in occurrenceDates) {
        // Skip if this date is after end date
        if (recurring.endDate != null) {
          final endDate = DateTime(
            recurring.endDate!.year,
            recurring.endDate!.month,
            recurring.endDate!.day,
          );
          if (occurrenceDate.isAfter(endDate)) break;
        }
        
        // Skip if transaction already exists
        if (_transactionExists(existingTransactions, recurring, occurrenceDate)) {
          // Update latest processed date even if transaction exists
          if (latestProcessedDate == null || occurrenceDate.isAfter(latestProcessedDate)) {
            latestProcessedDate = occurrenceDate;
          }
          continue;
        }
        
        // Create transaction for this occurrence
        final transaction = recurring.toTransaction(date: occurrenceDate);
        transactions.add(transaction);
        
        // Update latest processed date
        if (latestProcessedDate == null || occurrenceDate.isAfter(latestProcessedDate)) {
          latestProcessedDate = occurrenceDate;
        }
      }
      
      // Update last processed date to the most recent occurrence (even if we skipped some)
      if (latestProcessedDate != null && 
          (lastProcessedDate == null || latestProcessedDate.isAfter(lastProcessedDate))) {
        await updateRecurringTransaction(
          recurring.copyWith(lastProcessedDate: latestProcessedDate),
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

