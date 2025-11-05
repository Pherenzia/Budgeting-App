import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;
  static const String _transactionsKey = 'transactions';

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('SQLite is not supported on web platform');
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'budgeting_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type INTEGER NOT NULL,
        category INTEGER NOT NULL,
        date INTEGER NOT NULL,
        note TEXT
      )
    ''');
  }

  // Insert a new transaction
  Future<void> insertTransaction(budget_transaction.Transaction transaction) async {
    if (kIsWeb) {
      await _insertTransactionWeb(transaction);
    } else {
      final db = await database;
      await db.insert(
        'transactions',
        transaction.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // Get all transactions
  Future<List<budget_transaction.Transaction>> getTransactions() async {
    if (kIsWeb) {
      return await _getTransactionsWeb();
    } else {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'transactions',
        orderBy: 'date DESC',
      );
      return List.generate(maps.length, (i) => budget_transaction.Transaction.fromMap(maps[i]));
    }
  }

  // Get transactions by date range
  Future<List<budget_transaction.Transaction>> getTransactionsByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    if (kIsWeb) {
      final transactions = await _getTransactionsWeb();
      return transactions.where((transaction) {
        return transaction.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
               transaction.date.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();
    } else {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'transactions',
        where: 'date BETWEEN ? AND ?',
        whereArgs: [startDate.millisecondsSinceEpoch, endDate.millisecondsSinceEpoch],
        orderBy: 'date DESC',
      );
      return List.generate(maps.length, (i) => budget_transaction.Transaction.fromMap(maps[i]));
    }
  }

  // Get transactions by type
  Future<List<budget_transaction.Transaction>> getTransactionsByType(budget_transaction.TransactionType type) async {
    if (kIsWeb) {
      final transactions = await _getTransactionsWeb();
      return transactions.where((transaction) => transaction.type == type).toList();
    } else {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'transactions',
        where: 'type = ?',
        whereArgs: [type.index],
        orderBy: 'date DESC',
      );
      return List.generate(maps.length, (i) => budget_transaction.Transaction.fromMap(maps[i]));
    }
  }

  // Update a transaction
  Future<void> updateTransaction(budget_transaction.Transaction transaction) async {
    if (kIsWeb) {
      await _updateTransactionWeb(transaction);
    } else {
      final db = await database;
      await db.update(
        'transactions',
        transaction.toMap(),
        where: 'id = ?',
        whereArgs: [transaction.id],
      );
    }
  }

  // Delete a transaction
  Future<void> deleteTransaction(String id) async {
    if (kIsWeb) {
      await _deleteTransactionWeb(id);
    } else {
      final db = await database;
      await db.delete(
        'transactions',
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  // Get total income
  Future<double> getTotalIncome() async {
    if (kIsWeb) {
      final transactions = await _getTransactionsWeb();
      double total = 0.0;
      for (var transaction in transactions) {
        if (transaction.type == budget_transaction.TransactionType.income) {
          total += transaction.amount;
        }
      }
      return total;
    } else {
      final db = await database;
      final result = await db.rawQuery(
        'SELECT SUM(amount) as total FROM transactions WHERE type = ?',
        [budget_transaction.TransactionType.income.index],
      );
      return result.first['total'] as double? ?? 0.0;
    }
  }

  // Get total expenses
  Future<double> getTotalExpenses() async {
    if (kIsWeb) {
      final transactions = await _getTransactionsWeb();
      double total = 0.0;
      for (var transaction in transactions) {
        if (transaction.type == budget_transaction.TransactionType.expense) {
          total += transaction.amount;
        }
      }
      return total;
    } else {
      final db = await database;
      final result = await db.rawQuery(
        'SELECT SUM(amount) as total FROM transactions WHERE type = ?',
        [budget_transaction.TransactionType.expense.index],
      );
      return result.first['total'] as double? ?? 0.0;
    }
  }

  // Get balance (income - expenses)
  Future<double> getBalance() async {
    final income = await getTotalIncome();
    final expenses = await getTotalExpenses();
    return income - expenses;
  }

  // Get expenses by category
  Future<Map<budget_transaction.TransactionCategory, double>> getExpensesByCategory() async {
    if (kIsWeb) {
      final transactions = await _getTransactionsWeb();
      final expenseTransactions = transactions
          .where((t) => t.type == budget_transaction.TransactionType.expense)
          .toList();
      
      Map<budget_transaction.TransactionCategory, double> result = {};
      for (var transaction in expenseTransactions) {
        result[transaction.category] = (result[transaction.category] ?? 0.0) + transaction.amount;
      }
      return result;
    } else {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT category, SUM(amount) as total 
        FROM transactions 
        WHERE type = ? 
        GROUP BY category
      ''', [budget_transaction.TransactionType.expense.index]);
      
      Map<budget_transaction.TransactionCategory, double> result = {};
      for (var map in maps) {
        result[budget_transaction.TransactionCategory.values[map['category']]] = map['total'] as double;
      }
      return result;
    }
  }

  // Web-specific methods using SharedPreferences
  Future<void> _insertTransactionWeb(budget_transaction.Transaction transaction) async {
    final prefs = await SharedPreferences.getInstance();
    final transactions = await _getTransactionsWeb();
    transactions.add(transaction);
    await _saveTransactionsWeb(transactions);
  }

  Future<List<budget_transaction.Transaction>> _getTransactionsWeb() async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = prefs.getStringList(_transactionsKey) ?? [];
    return transactionsJson
        .map((json) => budget_transaction.Transaction.fromMap(jsonDecode(json)))
        .toList();
  }

  Future<void> _updateTransactionWeb(budget_transaction.Transaction transaction) async {
    final prefs = await SharedPreferences.getInstance();
    final transactions = await _getTransactionsWeb();
    final index = transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      transactions[index] = transaction;
      await _saveTransactionsWeb(transactions);
    }
  }

  Future<void> _deleteTransactionWeb(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final transactions = await _getTransactionsWeb();
    transactions.removeWhere((t) => t.id == id);
    await _saveTransactionsWeb(transactions);
  }

  Future<void> _saveTransactionsWeb(List<budget_transaction.Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = transactions
        .map((transaction) => jsonEncode(transaction.toMap()))
        .toList();
    await prefs.setStringList(_transactionsKey, transactionsJson);
  }

  // Clear all data
  Future<void> clearAllData() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_transactionsKey);
    } else {
      final db = await database;
      await db.delete('transactions');
    }
  }

  // Close database
  Future<void> close() async {
    if (!kIsWeb) {
      final db = await database;
      await db.close();
    }
  }
} 