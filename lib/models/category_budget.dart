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

  // Convert to Map for Firestore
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

  // Create from Firestore document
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

  // Copy with method for updates
  CategoryBudgetConfig copyWith({
    String? id,
    TransactionCategory? category,
    double? defaultMonthlyLimit,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CategoryBudgetConfig(
      id: id ?? this.id,
      category: category ?? this.category,
      defaultMonthlyLimit: defaultMonthlyLimit ?? this.defaultMonthlyLimit,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}






