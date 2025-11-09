import 'package:uuid/uuid.dart';
import 'package:budgeting_app/models/transaction.dart';

enum RecurrenceType {
  daily, // Every X days
  monthly, // Every Xth of the month
}

class RecurringTransaction {
  final String id;
  final String title;
  final double amount;
  final TransactionType type;
  final TransactionCategory category;
  final DateTime startDate;
  final DateTime? endDate; // Optional end date
  final RecurrenceType recurrenceType;
  final int recurrenceValue; // For daily: number of days, for monthly: day of month (1-31)
  final String? note;
  final bool isActive;
  final DateTime? lastProcessedDate; // Last date when transaction was created
  final DateTime createdAt;
  final DateTime? updatedAt;

  RecurringTransaction({
    String? id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.startDate,
    this.endDate,
    required this.recurrenceType,
    required this.recurrenceValue,
    this.note,
    this.isActive = true,
    this.lastProcessedDate,
    DateTime? createdAt,
    this.updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'id': id,
      'title': title,
      'amount': amount,
      'type': type.index,
      'category': category.index,
      'startDate': startDate.toIso8601String(),
      'recurrenceType': recurrenceType.index,
      'recurrenceValue': recurrenceValue,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
    
    // Add optional fields only if they exist
    if (endDate != null) {
      map['endDate'] = endDate!.toIso8601String();
    }
    if (note != null && note!.isNotEmpty) {
      map['note'] = note;
    }
    if (lastProcessedDate != null) {
      map['lastProcessedDate'] = lastProcessedDate!.toIso8601String();
    }
    if (updatedAt != null) {
      map['updatedAt'] = updatedAt!.toIso8601String();
    }
    
    return map;
  }

  // Create from Firestore document
  factory RecurringTransaction.fromMap(Map<String, dynamic> map) {
    return RecurringTransaction(
      id: map['id'],
      title: map['title'],
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.values[map['type'] as int],
      category: TransactionCategory.values[map['category'] as int],
      startDate: DateTime.parse(map['startDate']),
      endDate: map['endDate'] != null ? DateTime.parse(map['endDate']) : null,
      recurrenceType: RecurrenceType.values[map['recurrenceType'] as int],
      recurrenceValue: map['recurrenceValue'] as int,
      note: map['note'],
      isActive: map['isActive'] ?? true,
      lastProcessedDate:
          map['lastProcessedDate'] != null ? DateTime.parse(map['lastProcessedDate']) : null,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  // Copy with method for updates
  RecurringTransaction copyWith({
    String? id,
    String? title,
    double? amount,
    TransactionType? type,
    TransactionCategory? category,
    DateTime? startDate,
    DateTime? endDate,
    RecurrenceType? recurrenceType,
    int? recurrenceValue,
    String? note,
    bool? isActive,
    DateTime? lastProcessedDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RecurringTransaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      recurrenceType: recurrenceType ?? this.recurrenceType,
      recurrenceValue: recurrenceValue ?? this.recurrenceValue,
      note: note ?? this.note,
      isActive: isActive ?? this.isActive,
      lastProcessedDate: lastProcessedDate ?? this.lastProcessedDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  // Get next occurrence date
  DateTime? getNextOccurrenceDate() {
    if (!isActive) return null;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // If end date has passed, return null
    if (endDate != null && today.isAfter(endDate!)) return null;

    // If start date is in the future, return start date
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    if (today.isBefore(start)) return start;

    // Calculate next occurrence based on recurrence type
    if (recurrenceType == RecurrenceType.daily) {
      // Every X days
      final lastProcessed = lastProcessedDate != null
          ? DateTime(lastProcessedDate!.year, lastProcessedDate!.month, lastProcessedDate!.day)
          : start;
      
      DateTime nextDate = lastProcessed.add(Duration(days: recurrenceValue));
      
      // If next date is today or in the past, calculate from today
      if (nextDate.isBefore(today) || nextDate.isAtSameMomentAs(today)) {
        // Find next occurrence from today
        int daysSinceStart = today.difference(start).inDays;
        int occurrences = (daysSinceStart / recurrenceValue).floor();
        nextDate = start.add(Duration(days: (occurrences + 1) * recurrenceValue));
        
        // If next date is today, that's the next occurrence
        if (nextDate.isAtSameMomentAs(today)) {
          return nextDate;
        }
      }
      
      // Check if next date is before or equal to end date
      if (endDate != null) {
        final end = DateTime(endDate!.year, endDate!.month, endDate!.day);
        if (nextDate.isAfter(end)) return null;
      }
      
      return nextDate;
    } else {
      // Monthly - every Xth of the month
      DateTime nextDate;
      
      if (lastProcessedDate != null) {
        final last = lastProcessedDate!;
        // Start from next month after last processed
        final nextMonth = last.month == 12 ? 1 : last.month + 1;
        final nextYear = last.month == 12 ? last.year + 1 : last.year;
        nextDate = DateTime(nextYear, nextMonth, recurrenceValue);
      } else {
        // Start from current or next month
        if (today.day >= recurrenceValue) {
          // If today's day is >= recurrence value, next occurrence is next month
          final nextMonth = today.month == 12 ? 1 : today.month + 1;
          final nextYear = today.month == 12 ? today.year + 1 : today.year;
          nextDate = DateTime(nextYear, nextMonth, recurrenceValue);
        } else {
          // Next occurrence is this month
          nextDate = DateTime(today.year, today.month, recurrenceValue);
        }
      }
      
      // Handle cases where day doesn't exist in month (e.g., Feb 31)
      // If the day doesn't exist, use the last day of that month
      try {
        // Try to create the date with the exact day
        final testDate = DateTime(nextDate.year, nextDate.month, recurrenceValue);
        if (testDate.month != nextDate.month || testDate.day != recurrenceValue) {
          // Day doesn't exist in this month, use last day of month
          nextDate = DateTime(nextDate.year, nextDate.month + 1, 0);
        } else {
          nextDate = testDate;
        }
      } catch (e) {
        // If creation fails, use last day of month
        nextDate = DateTime(nextDate.year, nextDate.month + 1, 0);
      }
      
      // Check if next date is before or equal to end date
      if (endDate != null) {
        final end = DateTime(endDate!.year, endDate!.month, endDate!.day);
        if (nextDate.isAfter(end)) return null;
      }
      
      return nextDate;
    }
  }

  // Check if transaction should be created today
  bool shouldCreateToday() {
    if (!isActive) return false;

    final nextDate = getNextOccurrenceDate();
    if (nextDate == null) return false;

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final nextDateOnly = DateTime(nextDate.year, nextDate.month, nextDate.day);

    return todayDate.isAtSameMomentAs(nextDateOnly);
  }

  // Convert to regular Transaction for a specific date
  Transaction toTransaction({DateTime? date}) {
    final transactionDate = date ?? getNextOccurrenceDate() ?? DateTime.now();
    return Transaction(
      id: null, // New ID will be generated
      title: title,
      amount: amount,
      type: type,
      category: category,
      date: transactionDate,
      note: note,
    );
  }

  // Get description of recurrence pattern
  String getRecurrenceDescription() {
    if (recurrenceType == RecurrenceType.daily) {
      if (recurrenceValue == 1) {
        return 'Daily';
      } else {
        return 'Every $recurrenceValue days';
      }
    } else {
      // Monthly
      final day = recurrenceValue;
      String suffix;
      if (day == 1 || day == 21 || day == 31) {
        suffix = 'st';
      } else if (day == 2 || day == 22) {
        suffix = 'nd';
      } else if (day == 3 || day == 23) {
        suffix = 'rd';
      } else {
        suffix = 'th';
      }
      return 'Every ${day}$suffix of the month';
    }
  }
}

