# Budget Tracker App - Feature Roadmap & Implementation Guide

## 📋 Table of Contents

1. [Overview](#overview)
2. [High Priority Features](#high-priority-features)
3. [Medium Priority Features](#medium-priority-features)
4. [Future Enhancements](#future-enhancements)
5. [Implementation Guidelines](#implementation-guidelines)

---

## Overview

This document outlines potential features to enhance the Budget Tracker App, organized by priority with detailed implementation guidance. The app currently includes:

**Existing Core Features:**
- ✅ Transaction management (Add, Edit, Delete, Search, Filter)
- ✅ Recurring transactions with automatic processing
- ✅ Quick Add Subscriptions with category/provider grouping (2-column button layout)
- ✅ Budget tracking (Income, Expenses, Balance)
- ✅ Analytics screen with charts (Overview, Spending, Trends)
- ✅ User profiles with monthly budget settings and hourly wage
- ✅ Cloud synchronization via Firebase
- ✅ Google Sign-In authentication
- ✅ Delete transactions with confirmation and undo functionality

---

## High Priority Features

### 1. Category Budgets with Limits

**Priority:** ⭐⭐⭐⭐⭐  
**Complexity:** Medium  
**Impact:** High - Core budgeting functionality

#### Description
Allow users to set monthly spending limits for each expense category (Food, Entertainment, etc.) with visual progress tracking and warnings.

#### Implementation Details

**Data Model:** (`lib/models/category_budget.dart`)
```dart
import 'package:uuid/uuid.dart';
import 'package:budgeting_app/models/transaction.dart';

class CategoryBudget {
  final String id;
  final TransactionCategory category;
  final double monthlyLimit;
  final int year;
  final int month;
  final DateTime createdAt;
  final DateTime? updatedAt;

  CategoryBudget({
    String? id,
    required this.category,
    required this.monthlyLimit,
    required this.year,
    required this.month,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt;

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category.index,
      'monthlyLimit': monthlyLimit,
      'year': year,
      'month': month,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Create from Firestore document
  factory CategoryBudget.fromMap(Map<String, dynamic> map) {
    return CategoryBudget(
      id: map['id'],
      category: TransactionCategory.values[map['category'] as int],
      monthlyLimit: (map['monthlyLimit'] as num).toDouble(),
      year: map['year'] as int,
      month: map['month'] as int,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  // Copy with method for updates
  CategoryBudget copyWith({
    String? id,
    TransactionCategory? category,
    double? monthlyLimit,
    int? year,
    int? month,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CategoryBudget(
      id: id ?? this.id,
      category: category ?? this.category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      year: year ?? this.year,
      month: month ?? this.month,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

class CategoryBudgetConfig {
  final String id;
  final TransactionCategory category;
  final double defaultMonthlyLimit; // Recurring monthly limit
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  CategoryBudgetConfig({
    String? id,
    required this.category,
    required this.defaultMonthlyLimit,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt;

  // Similar toMap(), fromMap(), copyWith() methods...
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category.index,
      'defaultMonthlyLimit': defaultMonthlyLimit,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory CategoryBudgetConfig.fromMap(Map<String, dynamic> map) {
    return CategoryBudgetConfig(
      id: map['id'],
      category: TransactionCategory.values[map['category'] as int],
      defaultMonthlyLimit: (map['defaultMonthlyLimit'] as num).toDouble(),
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }
}
```

**Firestore Structure:**
```
/users/{userId}/
  ├── category_budgets/ (subcollection)
  │   └── {categoryBudgetId}/
  │       ├── category: int (TransactionCategory index)
  │       ├── monthlyLimit: double
  │       ├── year: int
  │       ├── month: int
  │       ├── createdAt: timestamp
  │       └── updatedAt: timestamp
  └── category_budget_configs/ (subcollection)
      └── {configId}/
          ├── category: int
          ├── defaultMonthlyLimit: double
          ├── isActive: bool
          ├── createdAt: timestamp
          └── updatedAt: timestamp
```

**Service:** (`lib/services/category_budget_service.dart`)
```dart
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budgeting_app/models/category_budget.dart';
import 'package:budgeting_app/models/transaction.dart';

class CategoryBudgetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get userId => _auth.currentUser?.uid;
  bool get isAuthenticated => _auth.currentUser != null;

  // Add or update category budget for a specific month
  Future<bool> addCategoryBudget(CategoryBudget budget) async {
    if (!isAuthenticated) return false;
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
    if (!isAuthenticated) return [];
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
    if (!isAuthenticated) return [];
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
    if (!isAuthenticated) return false;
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
    TransactionCategory category,
    List<Transaction> transactions,
  ) {
    final now = DateTime.now();
    return transactions
        .where((t) =>
            t.type == TransactionType.expense &&
            t.category == category &&
            t.date.year == now.year &&
            t.date.month == now.month)
        .fold(0.0, (sum, transaction) => sum + transaction.amount);
  }

  // Get remaining budget for a category
  double getRemainingBudget(
    CategoryBudget budget,
    List<Transaction> transactions,
  ) {
    final spent = getCurrentMonthSpending(budget.category, transactions);
    return budget.monthlyLimit - spent;
  }

  // Delete category budget
  Future<bool> deleteCategoryBudget(String budgetId) async {
    if (!isAuthenticated) return false;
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
```

**Provider:** (`lib/providers/category_budget_provider.dart`)
```dart
import 'package:flutter/foundation.dart';
import 'package:budgeting_app/models/category_budget.dart';
import 'package:budgeting_app/services/category_budget_service.dart';
import 'package:budgeting_app/models/transaction.dart';

class CategoryBudgetProvider with ChangeNotifier {
  final CategoryBudgetService _service = CategoryBudgetService();
  
  List<CategoryBudget> _categoryBudgets = [];
  List<CategoryBudgetConfig> _budgetConfigs = [];
  Map<TransactionCategory, double> _spendingByCategory = {};
  Map<TransactionCategory, double> _budgetsByCategory = {};
  bool _isLoading = false;

  List<CategoryBudget> get categoryBudgets => _categoryBudgets;
  List<CategoryBudgetConfig> get budgetConfigs => _budgetConfigs;
  Map<TransactionCategory, double> get spendingByCategory => _spendingByCategory;
  Map<TransactionCategory, double> get budgetsByCategory => _budgetsByCategory;
  bool get isLoading => _isLoading;

  // Load category budgets for current month
  Future<void> loadCategoryBudgets(int year, int month) async {
    _setLoading(true);
    try {
      _categoryBudgets = await _service.getCategoryBudgets(year, month);
      _updateBudgetsMap();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading category budgets: $e');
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

  // Update spending calculations
  void updateSpending(List<Transaction> transactions) {
    final now = DateTime.now();
    _spendingByCategory.clear();
    
    for (var transaction in transactions) {
      if (transaction.type == TransactionType.expense &&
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
  double getBudgetProgress(TransactionCategory category) {
    final budget = _budgetsByCategory[category] ?? 0.0;
    final spent = _spendingByCategory[category] ?? 0.0;
    if (budget == 0.0) return 0.0;
    return (spent / budget) * 100;
  }

  // Check if over budget
  bool isOverBudget(TransactionCategory category) {
    final budget = _budgetsByCategory[category] ?? 0.0;
    final spent = _spendingByCategory[category] ?? 0.0;
    return spent > budget;
  }

  // Get remaining budget
  double getRemainingBudget(TransactionCategory category) {
    final budget = _budgetsByCategory[category] ?? 0.0;
    final spent = _spendingByCategory[category] ?? 0.0;
    return budget - spent;
  }

  // Add or update category budget
  Future<bool> addCategoryBudget(CategoryBudget budget) async {
    _setLoading(true);
    try {
      final success = await _service.addCategoryBudget(budget);
      if (success) {
        await loadCategoryBudgets(budget.year, budget.month);
      }
      return success;
    } catch (e) {
      debugPrint('Error adding category budget: $e');
      return false;
    } finally {
      _setLoading(false);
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
}
```

**UI Components:**
- `lib/screens/category_budgets_screen.dart` - Main screen to manage all category budgets
  - List of all expense categories
  - Set/edit monthly limit for each
  - Progress indicators showing current spending vs limit
  - Quick setup from average spending
  
- `lib/widgets/category_budget_card.dart` - Display budget with progress bar
  - Category name and icon
  - Monthly limit
  - Current spending
  - Progress bar (color-coded)
  - Remaining amount
  
- `lib/widgets/budget_limit_indicator.dart` - Visual indicator widget
  - Green: < 80% spent
  - Yellow: 80-100% spent
  - Red: > 100% spent (over budget)
  
- Update `home_screen.dart` - Add budget warnings widget
  - Show categories approaching/over budget
  - Quick link to category budgets screen
  
- Update `analytics_screen.dart` - Add budget vs actual comparison
  - Show budgeted vs actual spending per category
  - Variance indicators

**Key Features:**
- Progress bars showing spending vs. limit (color-coded: green < 80%, yellow 80-100%, red > 100%)
- Percentage remaining display
- Warning when >80% spent
- Over-budget indicator when limit exceeded
- Quick budget setup from average spending (calculate average from last 3 months)
- Auto-create monthly budgets from configs

---

### 2. Export to CSV/PDF

**Priority:** ⭐⭐⭐⭐⭐  
**Complexity:** Low-Medium  
**Impact:** High - Essential for data portability and tax purposes

#### Description
Export transactions and reports to CSV (Excel) and PDF formats for record-keeping, tax preparation, and sharing.

#### Implementation Details

**Dependencies** (add to `pubspec.yaml`):
```yaml
dependencies:
  csv: ^5.1.1  # CSV export
  pdf: ^3.10.7  # PDF generation
  printing: ^5.12.0  # PDF printing/preview
  path_provider: ^2.1.1  # File system access
  share_plus: ^7.2.1  # Share files
  # intl is already included
```

**Service:** (`lib/services/export_service.dart`)
```dart
import 'dart:io';
import 'dart:typed_data';
import 'package:csv/csv.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:budgeting_app/models/transaction.dart';
import 'package:budgeting_app/providers/budget_provider.dart';

class ExportService {
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');
  final DateFormat _longDateFormat = DateFormat('MMMM dd, yyyy');
  final NumberFormat _currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  // Export transactions to CSV
  Future<String> exportTransactionsToCSV(
    List<Transaction> transactions, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final filtered = _filterByDateRange(transactions, startDate, endDate);
    
    final csvData = [
      ['Date', 'Title', 'Type', 'Category', 'Amount', 'Note'], // Header
      ...filtered.map((t) => [
        _dateFormat.format(t.date),
        t.title,
        t.type == TransactionType.income ? 'Income' : 'Expense',
        Transaction.getCategoryName(t.category),
        t.amount.toStringAsFixed(2),
        t.note ?? '',
      ]),
    ];

    final csvString = const ListToCsvConverter().convert(csvData);
    return csvString;
  }

  // Save CSV to file and share
  Future<void> exportAndShareCSV(
    List<Transaction> transactions, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final csvContent = await exportTransactionsToCSV(transactions, startDate: startDate, endDate: endDate);
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File('${directory.path}/transactions_$timestamp.csv');
    
    await file.writeAsString(csvContent);
    
    final xFile = XFile(file.path);
    await Share.shareXFiles([xFile], text: 'Transaction Export');
  }

  // Export transactions to PDF
  Future<Uint8List> exportTransactionsToPDF(
    List<Transaction> transactions,
    BudgetProvider budgetProvider, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final filtered = _filterByDateRange(transactions, startDate, endDate);
    final income = filtered.where((t) => t.type == TransactionType.income).fold(0.0, (sum, t) => sum + t.amount);
    final expenses = filtered.where((t) => t.type == TransactionType.expense).fold(0.0, (sum, t) => sum + t.amount);
    
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (context) => [
          // Header
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Transaction Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                if (startDate != null || endDate != null)
                  pw.Text(
                    'Period: ${startDate != null ? _longDateFormat.format(startDate) : "Start"} - ${endDate != null ? _longDateFormat.format(endDate) : "End"}',
                    style: pw.TextStyle(fontSize: 12),
                  ),
                pw.Text(
                  'Generated: ${_longDateFormat.format(DateTime.now())}',
                  style: pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
          
          pw.SizedBox(height: 20),
          
          // Summary Cards
          pw.Row(
            children: [
              _buildSummaryCard('Total Income', income, PdfColors.green),
              pw.SizedBox(width: 10),
              _buildSummaryCard('Total Expenses', expenses, PdfColors.red),
              pw.SizedBox(width: 10),
              _buildSummaryCard('Balance', income - expenses, PdfColors.blue),
            ],
          ),
          
          pw.SizedBox(height: 30),
          
          // Transaction Table
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            children: [
              // Header row
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                children: [
                  _buildTableCell('Date', isHeader: true),
                  _buildTableCell('Title', isHeader: true),
                  _buildTableCell('Type', isHeader: true),
                  _buildTableCell('Category', isHeader: true),
                  _buildTableCell('Amount', isHeader: true),
                ],
              ),
              // Data rows
              ...filtered.map((t) => pw.TableRow(
                children: [
                  _buildTableCell(_dateFormat.format(t.date)),
                  _buildTableCell(t.title),
                  _buildTableCell(t.type == TransactionType.income ? 'Income' : 'Expense'),
                  _buildTableCell(Transaction.getCategoryName(t.category)),
                  _buildTableCell(_currencyFormat.format(t.amount)),
                ],
              )),
            ],
          ),
        ],
      ),
    );

    return pdf.save();
  }

  // Save PDF and share
  Future<void> exportAndSharePDF(
    List<Transaction> transactions,
    BudgetProvider budgetProvider, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final pdfBytes = await exportTransactionsToPDF(transactions, budgetProvider, startDate: startDate, endDate: endDate);
    final directory = await getApplicationDocumentsDirectory();
    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File('${directory.path}/transaction_report_$timestamp.pdf');
    
    await file.writeAsBytes(pdfBytes);
    
    final xFile = XFile(file.path);
    await Share.shareXFiles([xFile], text: 'Transaction Report');
  }

  // Helper methods
  List<Transaction> _filterByDateRange(
    List<Transaction> transactions,
    DateTime? startDate,
    DateTime? endDate,
  ) {
    if (startDate == null && endDate == null) return transactions;
    
    return transactions.where((t) {
      if (startDate != null && t.date.isBefore(DateTime(startDate.year, startDate.month, startDate.day))) return false;
      if (endDate != null && t.date.isAfter(DateTime(endDate.year, endDate.month, endDate.day, 23, 59, 59))) return false;
      return true;
    }).toList();
  }

  pw.Widget _buildSummaryCard(String label, double amount, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        color: color.withOpacity(0.1),
        border: pw.Border.all(color: color),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: 12)),
          pw.SizedBox(height: 5),
          pw.Text(
            _currencyFormat.format(amount),
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 12 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
```

**UI Components:**
- `lib/screens/export_screen.dart` - Export options interface
  - Export format selection (CSV, PDF)
  - Date range picker
  - Filter options (category, type)
  - Preview option for PDF
  
- Add export button to `transactions_screen.dart` AppBar
  - Icon button that opens export screen
  
- Add export option to `analytics_screen.dart`
  - Export current view (with charts as images)

**Export Options:**
- Export all transactions
- Export by date range
- Export by category
- Export filtered transactions
- Include summary statistics in PDF
- Monthly/Yearly reports
- Share via system share sheet

**PDF Report Sections:**
1. Header with user info and date range
2. Summary cards (Total Income, Expenses, Balance)
3. Category breakdown table
4. Transaction list table
5. Footer with export date

---

### 3. Budget Alerts and Notifications

**Priority:** ⭐⭐⭐⭐⭐  
**Complexity:** Medium  
**Impact:** High - Proactive budget management

#### Description
Push notifications and in-app alerts when users approach or exceed budget limits, with daily/weekly spending summaries.

#### Implementation Details

**Dependencies:**
```yaml
dependencies:
  flutter_local_notifications: ^16.3.0  # Local notifications
  workmanager: ^0.5.2  # Background tasks (Android/iOS only, not web)
```

**Service:** (`lib/services/notification_service.dart`)
```dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:budgeting_app/models/category_budget.dart';
import 'package:budgeting_app/providers/category_budget_provider.dart';
import 'package:budgeting_app/models/transaction.dart';
import 'package:intl/intl.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(android: android, iOS: ios);
    
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
    
    _isInitialized = true;
    
    // Create notification channels (Android)
    await _createNotificationChannels();
  }

  Future<void> _createNotificationChannels() async {
    const androidChannel = AndroidNotificationChannel(
      'budget_alerts',
      'Budget Alerts',
      description: 'Notifications for budget warnings and alerts',
      importance: Importance.high,
    );
    
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - navigate to relevant screen
    debugPrint('Notification tapped: ${response.payload}');
  }

  Future<void> checkCategoryBudgets(
    CategoryBudgetProvider budgetProvider,
    List<CategoryBudget> budgets,
    List<Transaction> transactions,
  ) async {
    await initialize();
    
    for (var budget in budgets) {
      final progress = budgetProvider.getBudgetProgress(budget.category);
      final spent = budgetProvider.spendingByCategory[budget.category] ?? 0.0;
      final remaining = budgetProvider.getRemainingBudget(budget.category);
      
      if (progress >= 100) {
        await showOverBudgetAlert(budget, spent, remaining);
      } else if (progress >= 90) {
        await showBudgetWarning(budget, spent, remaining, 90);
      } else if (progress >= 80) {
        await showBudgetWarning(budget, spent, remaining, 80);
      }
    }
  }

  Future<void> showBudgetWarning(
    CategoryBudget budget,
    double spent,
    double remaining,
    int threshold,
  ) async {
    const android = AndroidNotificationDetails(
      'budget_alerts',
      'Budget Alerts',
      channelDescription: 'Notifications for budget warnings',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const details = NotificationDetails(android: android, iOS: ios);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    
    await _notifications.show(
      budget.category.index,
      'Budget Warning: ${Transaction.getCategoryName(budget.category)}',
      'You\'ve spent ${currencyFormat.format(spent)} of ${currencyFormat.format(budget.monthlyLimit)} ($threshold%). ${currencyFormat.format(remaining.abs())} remaining.',
      details,
      payload: 'category_budgets',
    );
  }

  Future<void> showOverBudgetAlert(
    CategoryBudget budget,
    double spent,
    double overBudget,
  ) async {
    const android = AndroidNotificationDetails(
      'budget_alerts',
      'Budget Alerts',
      channelDescription: 'Notifications for budget warnings',
      importance: Importance.max,
      priority: Priority.max,
      icon: '@mipmap/ic_launcher',
    );
    
    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const details = NotificationDetails(android: android, iOS: ios);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    
    await _notifications.show(
      budget.category.index + 1000, // Different ID for over-budget
      '⚠️ Over Budget: ${Transaction.getCategoryName(budget.category)}',
      'You\'ve exceeded your budget by ${currencyFormat.format(overBudget.abs())}!',
      details,
      payload: 'category_budgets',
    );
  }

  Future<void> sendDailySummary(
    double totalSpent,
    double dailyBudget,
    List<Transaction> todayTransactions,
  ) async {
    await initialize();
    
    const android = AndroidNotificationDetails(
      'budget_alerts',
      'Budget Alerts',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    
    const ios = DarwinNotificationDetails();
    const details = NotificationDetails(android: android, iOS: ios);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    
    await _notifications.show(
      9999, // Daily summary ID
      'Daily Spending Summary',
      'You spent ${currencyFormat.format(totalSpent)} today across ${todayTransactions.length} transactions.',
      details,
      payload: 'daily_summary',
    );
  }

  Future<void> sendWeeklySummary(
    double weeklySpent,
    double weeklyBudget,
    int transactionCount,
  ) async {
    await initialize();
    
    const android = AndroidNotificationDetails(
      'budget_alerts',
      'Budget Alerts',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    
    const ios = DarwinNotificationDetails();
    const details = NotificationDetails(android: android, iOS: ios);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    
    await _notifications.show(
      9998, // Weekly summary ID
      'Weekly Spending Summary',
      'This week: ${currencyFormat.format(weeklySpent)} spent across $transactionCount transactions.',
      details,
      payload: 'weekly_summary',
    );
  }

  Future<void> sendBillReminder(
    String recurringTransactionTitle,
    double amount,
    DateTime dueDate,
  ) async {
    await initialize();
    
    const android = AndroidNotificationDetails(
      'budget_alerts',
      'Budget Alerts',
      importance: Importance.high,
      priority: Priority.high,
    );
    
    const ios = DarwinNotificationDetails();
    const details = NotificationDetails(android: android, iOS: ios);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateFormat = DateFormat('MMM dd');
    
    await _notifications.show(
      dueDate.hashCode,
      'Bill Reminder',
      '$recurringTransactionTitle (${currencyFormat.format(amount)}) is due ${dateFormat.format(dueDate)}',
      details,
      payload: 'bill_reminder',
    );
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}
```

**Notification Settings Model:** (`lib/models/notification_settings.dart`)
```dart
class NotificationSettings {
  final bool categoryBudgetWarnings;
  final bool overBudgetAlerts;
  final bool dailySummary;
  final bool weeklySummary;
  final bool billReminders;
  final int warningThreshold; // 80, 90, etc.
  final TimeOfDay? dailySummaryTime;
  final int weeklySummaryDay; // 0 = Sunday, 6 = Saturday

  NotificationSettings({
    this.categoryBudgetWarnings = true,
    this.overBudgetAlerts = true,
    this.dailySummary = false,
    this.weeklySummary = true,
    this.billReminders = true,
    this.warningThreshold = 80,
    this.dailySummaryTime,
    this.weeklySummaryDay = 6, // Saturday
  });

  // toMap(), fromMap() methods for Firestore...
}
```

**Provider:** (`lib/providers/notification_settings_provider.dart`)
- Manage notification preferences
- Load/save settings from Firestore
- Enable/disable specific alert types

**Background Task:** (For Android/iOS - not web)
```dart
// lib/services/background_budget_checker.dart
// Use workmanager package to run daily checks
```

**UI Components:**
- `lib/screens/notification_settings_screen.dart`
  - Toggle switches for each notification type
  - Time picker for daily summary
  - Day selector for weekly summary
  - Threshold slider (80%, 90%, 100%)
  - Test notification button

**Alert Types:**
1. Category budget warnings (configurable thresholds: 80%, 90%, 100%)
2. Over-budget alerts
3. Daily spending summary
4. Weekly spending summary
5. Bill payment reminders (from recurring transactions - 3 days before due)
6. Unusual spending alerts (large transactions above average)

**Integration Points:**
- Call `checkCategoryBudgets()` after each transaction is added
- Schedule daily budget check on app startup
- Schedule daily/weekly summaries based on user preferences
- Check for upcoming recurring transactions daily

---

### 4. Savings Goals Tracking

**Priority:** ⭐⭐⭐⭐  
**Complexity:** Medium  
**Impact:** High - Motivates saving behavior

#### Description
Create savings goals (vacation, emergency fund, etc.) and track progress toward them with visual indicators.

#### Implementation Details

**Data Model:** (`lib/models/savings_goal.dart`)
```dart
import 'package:uuid/uuid.dart';

class SavingsGoal {
  final String id;
  final String name;
  final String? description;
  final double targetAmount;
  final double currentAmount;
  final DateTime? targetDate;
  final String? icon; // Emoji or icon identifier
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isCompleted;

  SavingsGoal({
    String? id,
    required this.name,
    this.description,
    required this.targetAmount,
    this.currentAmount = 0.0,
    this.targetDate,
    this.icon,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isCompleted = false,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt;

  double get progressPercentage => targetAmount > 0
      ? ((currentAmount / targetAmount) * 100).clamp(0.0, 100.0)
      : 0.0;
      
  double get remainingAmount => (targetAmount - currentAmount).clamp(0.0, double.infinity);
  
  int? get daysRemaining => targetDate != null
      ? targetDate!.difference(DateTime.now()).inDays
      : null;
      
  bool get isOnTrack {
    if (targetDate == null || currentAmount == 0.0) return true;
    final daysPassed = DateTime.now().difference(createdAt).inDays;
    final totalDays = targetDate!.difference(createdAt).inDays;
    if (totalDays == 0) return currentAmount >= targetAmount;
    
    final expectedProgress = daysPassed / totalDays;
    final actualProgress = currentAmount / targetAmount;
    return actualProgress >= expectedProgress - 0.1; // 10% tolerance
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'targetDate': targetDate?.toIso8601String(),
      'icon': icon,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Create from Firestore document
  factory SavingsGoal.fromMap(Map<String, dynamic> map) {
    return SavingsGoal(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      targetAmount: (map['targetAmount'] as num).toDouble(),
      currentAmount: (map['currentAmount'] as num).toDouble(),
      targetDate: map['targetDate'] != null ? DateTime.parse(map['targetDate']) : null,
      icon: map['icon'],
      isCompleted: map['isCompleted'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  // Copy with method for updates
  SavingsGoal copyWith({
    String? id,
    String? name,
    String? description,
    double? targetAmount,
    double? currentAmount,
    DateTime? targetDate,
    String? icon,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isCompleted,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      targetDate: targetDate ?? this.targetDate,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
```

**Firestore Structure:**
```
/users/{userId}/
  └── savings_goals/ (subcollection)
      └── {goalId}/
          ├── name: string
          ├── description: string
          ├── targetAmount: double
          ├── currentAmount: double
          ├── targetDate: timestamp (optional)
          ├── icon: string
          ├── isCompleted: bool
          ├── createdAt: timestamp
          └── updatedAt: timestamp
```

**Service:** (`lib/services/savings_goal_service.dart`)
```dart
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budgeting_app/models/savings_goal.dart';

class SavingsGoalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get userId => _auth.currentUser?.uid;
  bool get isAuthenticated => _auth.currentUser != null;

  // Add or update savings goal
  Future<bool> addSavingsGoal(SavingsGoal goal) async {
    if (!isAuthenticated) return false;
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_goals')
          .doc(goal.id)
          .set(goal.toMap());
      return true;
    } catch (e) {
      debugPrint('Error adding savings goal: $e');
      return false;
    }
  }

  // Get all savings goals
  Future<List<SavingsGoal>> getSavingsGoals() async {
    if (!isAuthenticated) return [];
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_goals')
          .orderBy('createdAt', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => SavingsGoal.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error getting savings goals: $e');
      return [];
    }
  }

  // Get active (incomplete) savings goals
  Future<List<SavingsGoal>> getActiveSavingsGoals() async {
    final all = await getSavingsGoals();
    return all.where((g) => !g.isCompleted).toList();
  }

  // Update goal progress
  Future<bool> updateGoalProgress(String goalId, double newAmount) async {
    if (!isAuthenticated) return false;
    try {
      final goal = await getGoalById(goalId);
      if (goal == null) return false;
      
      final isCompleted = newAmount >= goal.targetAmount;
      
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_goals')
          .doc(goalId)
          .update({
        'currentAmount': newAmount,
        'isCompleted': isCompleted,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Error updating goal progress: $e');
      return false;
    }
  }

  // Add amount to goal
  Future<bool> addToGoal(String goalId, double amount) async {
    if (!isAuthenticated) return false;
    try {
      final goal = await getGoalById(goalId);
      if (goal == null) return false;
      
      final newAmount = (goal.currentAmount + amount).clamp(0.0, goal.targetAmount);
      return await updateGoalProgress(goalId, newAmount);
    } catch (e) {
      debugPrint('Error adding to goal: $e');
      return false;
    }
  }

  // Get goal by ID
  Future<SavingsGoal?> getGoalById(String goalId) async {
    if (!isAuthenticated) return null;
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_goals')
          .doc(goalId)
          .get();
      
      if (!doc.exists) return null;
      return SavingsGoal.fromMap(doc.data()!);
    } catch (e) {
      debugPrint('Error getting goal: $e');
      return null;
    }
  }

  // Delete savings goal
  Future<bool> deleteSavingsGoal(String goalId) async {
    if (!isAuthenticated) return false;
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_goals')
          .doc(goalId)
          .delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting savings goal: $e');
      return false;
    }
  }
}
```

**Provider:** (`lib/providers/savings_goal_provider.dart`)
```dart
import 'package:flutter/foundation.dart';
import 'package:budgeting_app/models/savings_goal.dart';
import 'package:budgeting_app/services/savings_goal_service.dart';

class SavingsGoalProvider with ChangeNotifier {
  final SavingsGoalService _service = SavingsGoalService();
  
  List<SavingsGoal> _savingsGoals = [];
  bool _isLoading = false;

  List<SavingsGoal> get savingsGoals => _savingsGoals;
  List<SavingsGoal> get activeGoals => _savingsGoals.where((g) => !g.isCompleted).toList();
  List<SavingsGoal> get completedGoals => _savingsGoals.where((g) => g.isCompleted).toList();
  bool get isLoading => _isLoading;
  
  double get totalTargetAmount => _savingsGoals.fold(0.0, (sum, g) => sum + g.targetAmount);
  double get totalCurrentAmount => _savingsGoals.fold(0.0, (sum, g) => sum + g.currentAmount);

  // Load all savings goals
  Future<void> loadSavingsGoals() async {
    _setLoading(true);
    try {
      _savingsGoals = await _service.getSavingsGoals();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading savings goals: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Add savings goal
  Future<bool> addSavingsGoal(SavingsGoal goal) async {
    _setLoading(true);
    try {
      final success = await _service.addSavingsGoal(goal);
      if (success) {
        await loadSavingsGoals();
      }
      return success;
    } catch (e) {
      debugPrint('Error adding savings goal: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update goal progress
  Future<bool> updateGoalProgress(String goalId, double newAmount) async {
    try {
      final success = await _service.updateGoalProgress(goalId, newAmount);
      if (success) {
        await loadSavingsGoals();
      }
      return success;
    } catch (e) {
      debugPrint('Error updating goal progress: $e');
      return false;
    }
  }

  // Add amount to goal
  Future<bool> addToGoal(String goalId, double amount) async {
    try {
      final success = await _service.addToGoal(goalId, amount);
      if (success) {
        await loadSavingsGoals();
      }
      return success;
    } catch (e) {
      debugPrint('Error adding to goal: $e');
      return false;
    }
  }

  // Delete savings goal
  Future<bool> deleteSavingsGoal(String goalId) async {
    try {
      final success = await _service.deleteSavingsGoal(goalId);
      if (success) {
        await loadSavingsGoals();
      }
      return success;
    } catch (e) {
      debugPrint('Error deleting savings goal: $e');
      return false;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
```

**UI Components:**
- `lib/screens/savings_goals_screen.dart` - Manage goals
  - List of all goals (active and completed tabs)
  - Create new goal button
  - Edit/delete goals
  
- `lib/widgets/savings_goal_card.dart` - Progress card
  - Goal name and icon
  - Circular progress indicator
  - Current amount / Target amount
  - Progress percentage
  - Days remaining (if target date set)
  - "On track" indicator
  
- `lib/widgets/savings_rate_indicator.dart` - Savings rate widget
  - Calculate: (Income - Expenses) / Income * 100
  - Display as percentage
  - Show recommended savings rate (20%)
  
- Add goals section to `home_screen.dart`
  - Show top 3 active goals
  - Quick progress overview
  - Link to full goals screen
  
- Savings progress in `analytics_screen.dart`
  - Total savings across all goals
  - Savings rate calculation
  - Progress chart

**Key Features:**
- Create, edit, delete goals
- Manual progress updates (add/remove money)
- Automatic linking to income (allocate X% to goal) - Future enhancement
- Visual progress indicators (circular progress, progress bars)
- Completion celebrations (show confetti or success message)
- Target date countdown
- "On track" indicator (based on time vs. progress)

---

## Medium Priority Features

### 5. Receipt Photo Attachments

**Priority:** ⭐⭐⭐  
**Complexity:** Medium-High  
**Impact:** Medium - Helpful for expense tracking

#### Description
Attach photos of receipts to transactions for record-keeping and expense verification.

#### Implementation Details

**Dependencies:**
```yaml
dependencies:
  image_picker: ^1.0.7
  firebase_storage: ^11.6.0
  cached_network_image: ^3.3.1
  image: ^4.1.3  # Image compression
```

**Transaction Model Update:** (`lib/models/transaction.dart`)
Add field:
```dart
final List<String>? receiptImageUrls; // Firebase Storage URLs
```

**Service:** (`lib/services/receipt_service.dart`)
```dart
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart';

class ReceiptService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get userId => _auth.currentUser?.uid;
  bool get isAuthenticated => _auth.currentUser != null;

  // Upload receipt image
  Future<String> uploadReceiptImage(File imageFile, String transactionId) async {
    if (!isAuthenticated) throw Exception('User not authenticated');
    
    try {
      // Compress image
      final compressedFile = await _compressImage(imageFile);
      
      // Upload to Firebase Storage
      final ref = _storage.ref().child('receipts/$userId/$transactionId/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(compressedFile);
      
      // Get download URL
      final url = await ref.getDownloadURL();
      return url;
    } catch (e) {
      debugPrint('Error uploading receipt: $e');
      rethrow;
    }
  }

  // Upload multiple receipts
  Future<List<String>> uploadMultipleReceipts(List<File> images, String transactionId) async {
    final urls = <String>[];
    for (var image in images) {
      final url = await uploadReceiptImage(image, transactionId);
      urls.add(url);
    }
    return urls;
  }

  // Delete receipt image
  Future<void> deleteReceiptImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      debugPrint('Error deleting receipt: $e');
    }
  }

  // Compress image to reduce file size
  Future<File> _compressImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);
    if (image == null) return imageFile;
    
    // Resize if too large (max 1920px width)
    img.Image resized = image;
    if (image.width > 1920) {
      resized = img.copyResize(image, width: 1920);
    }
    
    // Compress JPEG quality to 85%
    final compressed = img.encodeJpg(resized, quality: 85);
    final tempFile = File('${imageFile.path}_compressed.jpg');
    await tempFile.writeAsBytes(compressed);
    
    return tempFile;
  }
}
```

**Firebase Storage Structure:**
```
receipts/
  └── {userId}/
      └── {transactionId}/
          └── {timestamp}.jpg
```

**UI Components:**
- Update `add_transaction_screen.dart`
  - Add photo picker button
  - Display selected receipt thumbnails
  - Remove receipt option
  
- `lib/widgets/receipt_image_viewer.dart`
  - Full-screen receipt viewer
  - Zoom and pan
  - Delete receipt option
  
- Update transaction detail views
  - Show receipt thumbnails
  - Tap to view full-screen

**Features:**
- Capture receipt with camera
- Select from gallery
- Multiple receipts per transaction
- View full-screen receipts
- Delete receipts
- Compress images before upload (reduce storage costs)
- Receipt gallery view

---

### 6. Transaction Tags/Labels

**Priority:** ⭐⭐⭐  
**Complexity:** Low-Medium  
**Impact:** Medium - Enhanced organization

#### Description
Add custom tags/labels to transactions (e.g., "Business", "Tax Deductible", "Personal") for better organization and filtering.

#### Implementation Details

**Data Model Update:** (`lib/models/transaction.dart`)
Add field:
```dart
final List<String>? tags; // Tag IDs
```

**Data Model:** (`lib/models/transaction_tag.dart`)
```dart
class TransactionTag {
  final String id;
  final String name;
  final String color; // Hex color code
  final DateTime createdAt;

  TransactionTag({
    String? id,
    required this.name,
    required this.color,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  // toMap(), fromMap(), copyWith() methods...
}
```

**Firestore Structure:**
```
/users/{userId}/
  ├── transactions/{transactionId}/
  │   └── tags: array<string> (tag IDs)
  └── transaction_tags/ (subcollection)
      └── {tagId}/
          ├── name: string
          └── color: string
```

**Service:** (`lib/services/transaction_tag_service.dart`)
- CRUD operations for tags
- Get all tags for user
- Get transactions by tag

**UI Components:**
- `lib/screens/manage_tags_screen.dart`
  - Create/edit tags
  - Color picker
  - Delete tags
  
- `lib/widgets/tag_chip.dart`
  - Display tag with color
  - Tap to filter
  
- Update `add_transaction_screen.dart`
  - Tag selector (multi-select chips)
  
- Update filter in `transactions_screen.dart`
  - Filter by tags (multi-select)
  - Tag filter chips

**Features:**
- Create custom tags with colors
- Assign multiple tags to transactions
- Filter transactions by tags
- Tag statistics (spending by tag)
- Pre-defined tags (Business, Personal, Tax Deductible)
- Tag suggestions based on category

---

### 7. Weekly/Daily Spending Views

**Priority:** ⭐⭐⭐  
**Complexity:** Low  
**Impact:** Medium - Better time-based insights

#### Description
Add weekly and daily breakdown views of spending in addition to monthly views.

#### Implementation Details

**Provider Updates:** (`lib/providers/budget_provider.dart`)
Add methods:
```dart
// Get transactions for a specific week
List<Transaction> getWeeklyTransactions(DateTime weekStart) {
  final weekEnd = weekStart.add(const Duration(days: 6));
  return _transactions.where((t) {
    return t.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
           t.date.isBefore(weekEnd.add(const Duration(days: 1)));
  }).toList();
}

// Get transactions for a specific day
List<Transaction> getDailyTransactions(DateTime date) {
  return _transactions.where((t) {
    return t.date.year == date.year &&
           t.date.month == date.month &&
           t.date.day == date.day;
  }).toList();
}

// Get weekly spending
double getWeeklySpending(DateTime weekStart) {
  return getWeeklyTransactions(weekStart)
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);
}

// Get daily spending
double getDailySpending(DateTime date) {
  return getDailyTransactions(date)
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);
}

// Get daily spending map for a month
Map<DateTime, double> getDailySpendingMap(int year, int month) {
  final map = <DateTime, double>{};
  final transactions = getMonthlyTransactions(year, month)
      .where((t) => t.type == TransactionType.expense)
      .toList();
  
  for (var transaction in transactions) {
    final date = DateTime(transaction.date.year, transaction.date.month, transaction.date.day);
    map[date] = (map[date] ?? 0.0) + transaction.amount;
  }
  
  return map;
}
```

**UI Components:**
- Update `analytics_screen.dart`
  - Add Daily/Weekly tabs alongside existing tabs
  - Daily spending bar chart
  - Weekly spending summary cards
  
- `lib/widgets/daily_spending_chart.dart`
  - Bar chart showing daily spending for a month
  - Hover/tap to see details
  
- `lib/widgets/weekly_spending_card.dart`
  - Show current week spending
  - Comparison to previous week
  - Average daily spending for week
  
- `lib/widgets/daily_spending_calendar.dart`
  - Calendar view with daily totals
  - Color-coded by spending amount
  - Tap day to see transactions

**Features:**
- View spending by day
- View spending by week
- Calendar view with daily totals
- Week-over-week comparison
- Daily spending averages
- "Today's spending" widget for home screen

---

### 8. Cash Flow Forecasting

**Priority:** ⭐⭐⭐  
**Complexity:** Medium  
**Impact:** Medium - Planning tool

#### Description
Project future balance based on recurring transactions and spending patterns.

#### Implementation Details

**Service:** (`lib/services/forecasting_service.dart`)
```dart
import 'package:budgeting_app/models/transaction.dart';
import 'package:budgeting_app/models/recurring_transaction.dart';
import 'package:budgeting_app/providers/budget_provider.dart';

class ForecastingService {
  // Project month-end balance
  Future<double> projectMonthEndBalance(
    BudgetProvider budgetProvider,
    List<RecurringTransaction> recurringTransactions,
    DateTime currentDate,
  ) async {
    final currentBalance = budgetProvider.balance;
    final monthStart = DateTime(currentDate.year, currentDate.month, 1);
    final monthEnd = DateTime(currentDate.year, currentDate.month + 1, 0);
    
    // Get remaining recurring transactions for the month
    double projectedIncome = 0.0;
    double projectedExpenses = 0.0;
    
    for (var recurring in recurringTransactions.where((r) => r.isActive)) {
      // Check if this recurring transaction will occur before month end
      final nextDate = recurring.getNextOccurrenceDate();
      if (nextDate != null && 
          nextDate.isAfter(currentDate) && 
          nextDate.isBefore(monthEnd.add(const Duration(days: 1)))) {
        if (recurring.type == TransactionType.income) {
          projectedIncome += recurring.amount;
        } else {
          projectedExpenses += recurring.amount;
        }
      }
    }
    
    // Calculate average daily spending from current month
    final daysPassed = currentDate.day;
    final currentMonthExpenses = budgetProvider.getMonthlyExpenses(currentDate.year, currentDate.month);
    final avgDailyExpense = daysPassed > 0 ? currentMonthExpenses / daysPassed : 0.0;
    final daysRemaining = monthEnd.day - currentDate.day;
    final projectedDailyExpenses = avgDailyExpense * daysRemaining;
    
    return currentBalance + projectedIncome - projectedExpenses - projectedDailyExpenses;
  }

  // Get projected balance for date range
  Map<DateTime, double> getProjectedBalance(
    DateTime startDate,
    DateTime endDate,
    double currentBalance,
    List<RecurringTransaction> recurringTransactions,
    double averageDailySpending,
  ) {
    final projected = <DateTime, double>{};
    double balance = currentBalance;
    
    for (var date = startDate; date.isBefore(endDate.add(const Duration(days: 1))); date = date.add(const Duration(days: 1))) {
      // Add recurring transactions for this date
      for (var recurring in recurringTransactions.where((r) => r.isActive)) {
        if (recurring.shouldCreateOnDate(date)) {
          if (recurring.type == TransactionType.income) {
            balance += recurring.amount;
          } else {
            balance -= recurring.amount;
          }
        }
      }
      
      // Subtract average daily spending
      balance -= averageDailySpending;
      
      projected[date] = balance;
    }
    
    return projected;
  }

  // Identify tight financial periods (when balance might go negative)
  List<DateTime> identifyTightFinancialPeriods(
    Map<DateTime, double> projectedBalance,
  ) {
    final tightPeriods = <DateTime>[];
    
    for (var entry in projectedBalance.entries) {
      if (entry.value < 0) {
        tightPeriods.add(entry.key);
      }
    }
    
    return tightPeriods;
  }

  // Calculate days until negative balance
  int? daysUntilNegativeBalance(
    Map<DateTime, double> projectedBalance,
  ) {
    for (var entry in projectedBalance.entries.toList()..sort((a, b) => a.key.compareTo(b.key))) {
      if (entry.value < 0) {
        return entry.key.difference(DateTime.now()).inDays;
      }
    }
    return null;
  }
}
```

**UI Components:**
- `lib/widgets/forecast_card.dart`
  - Show projected month-end balance
  - Trend indicator (up/down arrow)
  - "Days until negative balance" warning
  
- `lib/widgets/cash_flow_calendar.dart`
  - Calendar with projected balances
  - Color-coded (green for positive, red for negative)
  - Show recurring transactions on their dates
  
- `lib/screens/forecasting_screen.dart`
  - Detailed forecast view
  - Projected balance chart
  - List of upcoming recurring transactions
  - Tight financial periods highlighted

**Features:**
- Projected month-end balance
- Cash flow calendar (money in vs. out)
- Identify tight financial periods
- "Days until negative balance" warning
- Forecast scenarios (what-if analysis)
- Account for recurring transactions
- Use average spending patterns

---

## Future Enhancements

### 9. Calendar Design Improvements

**Priority:** ⭐⭐⭐  
**Complexity:** Medium  
**Impact:** Medium - Better user experience and visual appeal

#### Description
Redesign the upcoming recurring transactions calendar widget on the home screen to improve its visual appearance and user experience. The current calendar implementation is functional but needs significant design improvements.

#### Implementation Details

**Current Issues:**
- Calendar appearance is not visually appealing
- Cell styling and layout need refinement
- Color scheme and typography need improvement
- Overall polish and modern design elements are lacking

**Proposed Improvements:**
- Modern, clean calendar design with better spacing and typography
- Improved color scheme that matches app theme
- Better visual indicators for days with events (income/expense dots)
- Enhanced cell styling with subtle shadows and borders
- Improved header design (if re-enabled)
- Better visual feedback on interactions (hover, tap states)
- Consider alternative calendar packages or custom design
- Responsive design improvements for different screen sizes
- Better integration with Material Design 3 guidelines

**UI Components:**
- Redesign `lib/widgets/upcoming_recurring_calendar.dart`
- Consider creating custom calendar widget instead of using `calendar_view` package
- Improve event indicators (income/expense dots) with better styling
- Add smooth animations and transitions
- Improve event details dialog design

**Design Goals:**
- Make calendar visually appealing and modern
- Ensure it fits seamlessly with the rest of the app's design language
- Improve readability and usability
- Add subtle animations for better user experience

---

### 10. Multi-Account Support

**Priority:** ⭐⭐  
**Complexity:** High  
**Impact:** High for users with multiple accounts

#### Description
Support multiple financial accounts (Checking, Savings, Credit Cards, Cash) with individual balance tracking.

#### Implementation Details

**Data Model:** (`lib/models/account.dart`)
```dart
enum AccountType { checking, savings, creditCard, cash, investment }

class Account {
  final String id;
  final String name;
  final AccountType type;
  final double currentBalance;
  final String? accountNumber; // Last 4 digits
  final String? institution;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;
}
```

**Transaction Model Update:**
```dart
class Transaction {
  // ... existing fields ...
  final String? accountId; // Which account this transaction belongs to
}
```

**Firestore Structure:**
```
/users/{userId}/
  ├── accounts/ (subcollection)
  │   └── {accountId}/
  └── transactions/{transactionId}/
      └── accountId: string (optional)
```

**Features:**
- Create/edit/delete accounts
- Transfer between accounts (creates two transactions)
- Account balance tracking
- Filter transactions by account
- Account-specific budgets
- Account balance history

---

### 11. Expense Splitting

**Priority:** ⭐⭐  
**Complexity:** High  
**Impact:** Medium - Useful for shared expenses

#### Description
Split single expenses across multiple categories or with other people (roommates, friends).

#### Implementation Details

**Data Model:** (`lib/models/split_expense.dart`)
```dart
class SplitExpense {
  final String id;
  final String transactionId;
  final String userId; // Who owes/is owed (could be yourself or another person)
  final double amount;
  final bool isPaid;
  final DateTime? paidDate;
}
```

**Transaction Model Update:**
```dart
class Transaction {
  // ... existing fields ...
  final bool isSplit; // Is this expense split?
  final List<SplitExpense>? splitExpenses;
}
```

**Features:**
- Split expense across categories
- Split expense with people (track who paid what)
- Settlement tracking
- Split receipt scanning
- IOUs tracking

---

### 12. Receipt Scanning/OCR

**Priority:** ⭐⭐  
**Complexity:** High  
**Impact:** Medium - Convenience feature

#### Description
Use OCR to automatically extract transaction details from receipt photos.

#### Implementation Details

**Dependencies:**
```yaml
dependencies:
  google_mlkit_text_recognition: ^0.11.0  # OCR
  # OR
  firebase_ml_vision: ^0.12.0+1  # Firebase ML Kit
```

**Service:** (`lib/services/receipt_ocr_service.dart`)
```dart
class ReceiptOCRService {
  Future<ReceiptData?> extractReceiptData(File receiptImage);
}

class ReceiptData {
  final String? merchantName;
  final DateTime? date;
  final double? totalAmount;
  final List<ReceiptItem>? items;
}
```

**Features:**
- Extract text from receipt images
- Parse merchant name, date, amount
- Auto-fill transaction form
- Extract line items (optional)

---

### 13. Advanced Insights Dashboard

**Priority:** ⭐⭐  
**Complexity:** Medium  
**Impact:** Medium - User engagement

#### Description
AI-powered insights and spending pattern analysis.

#### Features:**
- "Your biggest spending day is Friday"
- Average transaction size by category
- Spending velocity analysis
- Unusual spending detection (transactions significantly above average)
- Comparison to previous periods
- Personalized savings recommendations
- Spending trends over time

---

## Implementation Guidelines

### General Development Process

1. **Create Data Models First**
   - Define the model class in `lib/models/`
   - Implement `toMap()` and `fromMap()` for Firestore
   - Add `copyWith()` for updates
   - Include validation methods

2. **Create Firestore Service**
   - Add methods in appropriate service file or create new one
   - Follow existing patterns in `cloud_database_service.dart`
   - Include error handling and debug logging
   - Check authentication before operations

3. **Create Provider (State Management)**
   - Extend `ChangeNotifier`
   - Load data in `initializeData()` method
   - Notify listeners on changes
   - Handle loading and error states

4. **Build UI Components**
   - Create screen files in `lib/screens/`
   - Create reusable widgets in `lib/widgets/`
   - Follow Material Design 3 patterns
   - Ensure responsive design for different screen sizes

5. **Integrate with Existing Features**
   - Update `home_screen.dart` if needed
   - Add navigation from appropriate screens
   - Update `analytics_screen.dart` if relevant
   - Update `budget_provider.dart` to calculate new metrics

### Code Patterns to Follow

**Service Pattern:**
```dart
class ExampleService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  String? get userId => _auth.currentUser?.uid;
  bool get isAuthenticated => _auth.currentUser != null;
  
  Future<bool> addItem(Item item) async {
    if (!isAuthenticated) {
      debugPrint('User not authenticated');
      return false;
    }
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('items')
          .doc(item.id)
          .set(item.toMap());
      return true;
    } catch (e) {
      debugPrint('Error adding item: $e');
      return false;
    }
  }
}
```

**Provider Pattern:**
```dart
class ExampleProvider with ChangeNotifier {
  final ExampleService _service = ExampleService();
  List<Item> _items = [];
  bool _isLoading = false;
  String? _error;
  
  List<Item> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  Future<void> loadItems() async {
    _setLoading(true);
    _error = null;
    try {
      _items = await _service.getItems();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load items: ${e.toString()}';
      debugPrint('Error loading items: $e');
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
```

### Testing Checklist

For each feature:
- [ ] Test CRUD operations
- [ ] Test error handling (network failures, invalid data)
- [ ] Test with multiple users (Firestore security rules)
- [ ] Test on Web, Android, iOS
- [ ] Verify Firebase console data structure
- [ ] Test edge cases (empty lists, null values, boundary conditions)
- [ ] Performance test with large datasets
- [ ] Test offline behavior (if applicable)
- [ ] Test data migration from old structure (if applicable)

### Firebase Security Rules

Update Firestore security rules for new collections:
```javascript
match /users/{userId}/category_budgets/{budgetId} {
  allow read, write: if request.auth != null && request.auth.uid == userId;
}

match /users/{userId}/savings_goals/{goalId} {
  allow read, write: if request.auth != null && request.auth.uid == userId;
}

match /users/{userId}/transaction_tags/{tagId} {
  allow read, write: if request.auth != null && request.auth.uid == userId;
}
```

### Firebase Storage Rules

For receipt images:
```javascript
match /receipts/{userId}/{transactionId}/{allPaths=**} {
  allow read, write: if request.auth != null && request.auth.uid == userId;
}
```

### Integration Order Recommendation

1. **Phase 1: Core Budgeting**
   - Category Budgets with Limits
   - Budget Alerts and Notifications

2. **Phase 2: Data Management**
   - Export to CSV/PDF
   - Receipt Photo Attachments

3. **Phase 3: Enhanced Tracking**
   - Savings Goals Tracking
   - Transaction Tags/Labels

4. **Phase 4: Analytics & Insights**
   - Weekly/Daily Spending Views
   - Cash Flow Forecasting
   - Advanced Insights Dashboard

5. **Phase 5: Advanced Features**
   - Multi-Account Support
   - Expense Splitting
   - Receipt Scanning/OCR

---

## Priority Ranking Summary

### Must-Have (Implement First)
1. ⭐⭐⭐⭐⭐ **Category Budgets with Limits** - Core budgeting functionality
2. ⭐⭐⭐⭐⭐ **Export to CSV/PDF** - Essential for data portability
3. ⭐⭐⭐⭐⭐ **Budget Alerts and Notifications** - Proactive budget management
4. ⭐⭐⭐⭐ **Savings Goals Tracking** - Motivates saving behavior

### Should-Have (Next Phase)
5. ⭐⭐⭐ **Receipt Photo Attachments** - Helpful for expense tracking
6. ⭐⭐⭐ **Transaction Tags/Labels** - Enhanced organization
7. ⭐⭐⭐ **Weekly/Daily Spending Views** - Better time-based insights
8. ⭐⭐⭐ **Cash Flow Forecasting** - Planning tool

### Nice-to-Have (Future)
9. ⭐⭐⭐ **Calendar Design Improvements** - Better user experience and visual appeal
10. ⭐⭐ **Multi-Account Support** - For users with multiple accounts
11. ⭐⭐ **Expense Splitting** - Useful for shared expenses
12. ⭐⭐ **Receipt Scanning/OCR** - Convenience feature
13. ⭐⭐ **Advanced Insights Dashboard** - User engagement

---

**Last Updated:** 2025-11-28  
**Document Version:** 1.0.0  
**Next Review:** After implementing Phase 1 features


