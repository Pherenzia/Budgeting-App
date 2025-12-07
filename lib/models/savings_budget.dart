import 'package:uuid/uuid.dart';

class SavingsBudget {
  final String id;
  final double monthlyTarget;
  final int year;
  final int month;
  final DateTime createdAt;
  final DateTime? updatedAt;

  SavingsBudget({
    String? id,
    required this.monthlyTarget,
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
      'monthlyTarget': monthlyTarget,
      'year': year,
      'month': month,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Create from Firestore document
  factory SavingsBudget.fromMap(Map<String, dynamic> map) {
    return SavingsBudget(
      id: map['id'],
      monthlyTarget: (map['monthlyTarget'] as num).toDouble(),
      year: map['year'] as int,
      month: map['month'] as int,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  // Copy with method for updates
  SavingsBudget copyWith({
    String? id,
    double? monthlyTarget,
    int? year,
    int? month,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SavingsBudget(
      id: id ?? this.id,
      monthlyTarget: monthlyTarget ?? this.monthlyTarget,
      year: year ?? this.year,
      month: month ?? this.month,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

class SavingsBudgetConfig {
  final String id;
  final double defaultMonthlyTarget; // Recurring monthly target
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;

  SavingsBudgetConfig({
    String? id,
    required this.defaultMonthlyTarget,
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
      'defaultMonthlyTarget': defaultMonthlyTarget,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Create from Firestore document
  factory SavingsBudgetConfig.fromMap(Map<String, dynamic> map) {
    return SavingsBudgetConfig(
      id: map['id'],
      defaultMonthlyTarget: (map['defaultMonthlyTarget'] as num).toDouble(),
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  // Copy with method for updates
  SavingsBudgetConfig copyWith({
    String? id,
    double? defaultMonthlyTarget,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SavingsBudgetConfig(
      id: id ?? this.id,
      defaultMonthlyTarget: defaultMonthlyTarget ?? this.defaultMonthlyTarget,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}

