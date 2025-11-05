import 'package:uuid/uuid.dart';
import 'package:flutter/material.dart';

enum TransactionType { income, expense }

// Expense Categories
enum ExpenseCategory {
  food,
  transportation,
  entertainment,
  shopping,
  healthcare,
  education,
  housing,
  utilities,
  other
}

// Income Categories
enum IncomeCategory {
  work,
  sideHustle,
  dividends,
  gifts,
  freelance,
  investment,
  rental,
  other
}

// Combined category enum for backward compatibility
enum TransactionCategory {
  // Expense categories
  food,
  transportation,
  entertainment,
  shopping,
  healthcare,
  education,
  housing,
  utilities,
  // Income categories (old names for backward compatibility)
  salary, // Maps to work
  freelance,
  investment,
  other
}

class Transaction {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final TransactionCategory category;
  final DateTime date;
  final String? note;

  Transaction({
    String? id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.index,
      'category': category.index,
      'date': date.millisecondsSinceEpoch,
      'note': note,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      title: map['title'],
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.values[map['type'] as int],
      category: TransactionCategory.values[map['category'] as int],
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      note: map['note'] as String?,
    );
  }

  Transaction copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    TransactionCategory? category,
    DateTime? date,
    String? note,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  // Get categories for a specific transaction type
  static List<TransactionCategory> getCategoriesForType(TransactionType type) {
    if (type == TransactionType.income) {
      return [
        TransactionCategory.salary, // Work
        TransactionCategory.freelance, // Side Hustle
        TransactionCategory.investment, // Dividends
        TransactionCategory.other, // Gifts & Other
      ];
    } else {
      return [
        TransactionCategory.food,
        TransactionCategory.transportation,
        TransactionCategory.entertainment,
        TransactionCategory.shopping,
        TransactionCategory.healthcare,
        TransactionCategory.education,
        TransactionCategory.housing,
        TransactionCategory.utilities,
        TransactionCategory.other,
      ];
    }
  }

  // Get income categories as TransactionCategory enum
  static List<TransactionCategory> getIncomeCategories() {
    return [
      TransactionCategory.salary, // work
      TransactionCategory.freelance, // sideHustle
      TransactionCategory.investment, // dividends
      TransactionCategory.other, // gifts, rental, other
    ];
  }

  // Get expense categories as TransactionCategory enum
  static List<TransactionCategory> getExpenseCategories() {
    return [
      TransactionCategory.food,
      TransactionCategory.transportation,
      TransactionCategory.entertainment,
      TransactionCategory.shopping,
      TransactionCategory.healthcare,
      TransactionCategory.education,
      TransactionCategory.housing,
      TransactionCategory.utilities,
      TransactionCategory.other,
    ];
  }

  static String getCategoryName(TransactionCategory category, {TransactionType? type}) {
    // If type is provided, use it for better context
    if (type == TransactionType.income) {
      switch (category) {
        case TransactionCategory.salary:
          return 'Work';
        case TransactionCategory.freelance:
          return 'Side Hustle';
        case TransactionCategory.investment:
          return 'Dividends';
        case TransactionCategory.other:
          return 'Gifts & Other';
        default:
          // Fallback for expense categories shown as income
          return 'Other';
      }
    }
    
    // Default expense categories
    switch (category) {
      case TransactionCategory.food:
        return 'Food & Dining';
      case TransactionCategory.transportation:
        return 'Transportation';
      case TransactionCategory.entertainment:
        return 'Entertainment';
      case TransactionCategory.shopping:
        return 'Shopping';
      case TransactionCategory.healthcare:
        return 'Healthcare';
      case TransactionCategory.education:
        return 'Education';
      case TransactionCategory.housing:
        return 'Housing';
      case TransactionCategory.utilities:
        return 'Utilities';
      case TransactionCategory.salary:
        return 'Work';
      case TransactionCategory.freelance:
        return 'Side Hustle';
      case TransactionCategory.investment:
        return 'Dividends';
      case TransactionCategory.other:
        return 'Other';
    }
  }

  static IconData getCategoryIcon(TransactionCategory category, {TransactionType? type}) {
    // If type is provided, use income-specific icons
    if (type == TransactionType.income) {
      switch (category) {
        case TransactionCategory.salary:
          return Icons.business_center;
        case TransactionCategory.freelance:
          return Icons.work_outline;
        case TransactionCategory.investment:
          return Icons.account_balance;
        case TransactionCategory.other:
          return Icons.card_giftcard;
        default:
          return Icons.more_horiz;
      }
    }
    
    // Default expense category icons
    switch (category) {
      case TransactionCategory.food:
        return Icons.restaurant;
      case TransactionCategory.transportation:
        return Icons.directions_car;
      case TransactionCategory.entertainment:
        return Icons.movie;
      case TransactionCategory.shopping:
        return Icons.shopping_bag;
      case TransactionCategory.healthcare:
        return Icons.medical_services;
      case TransactionCategory.education:
        return Icons.school;
      case TransactionCategory.housing:
        return Icons.home;
      case TransactionCategory.utilities:
        return Icons.electric_bolt;
      case TransactionCategory.salary:
        return Icons.business_center;
      case TransactionCategory.freelance:
        return Icons.work_outline;
      case TransactionCategory.investment:
        return Icons.account_balance;
      case TransactionCategory.other:
        return Icons.more_horiz;
    }
  }
} 