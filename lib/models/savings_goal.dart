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




