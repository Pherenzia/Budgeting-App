import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/models/recurring_transaction.dart';
import 'package:budgeting_app/models/transaction.dart';
import 'package:budgeting_app/providers/recurring_transaction_provider.dart';
import 'package:budgeting_app/screens/recurring_transactions_screen.dart';

/// Custom calendar widget showing upcoming recurring transactions
class UpcomingRecurringCalendar extends StatefulWidget {
  final int daysToShow; // Number of days ahead to show (default: 30)
  
  const UpcomingRecurringCalendar({
    super.key,
    this.daysToShow = 30,
  });

  @override
  State<UpcomingRecurringCalendar> createState() => _UpcomingRecurringCalendarState();
}

class _UpcomingRecurringCalendarState extends State<UpcomingRecurringCalendar> {
  DateTime _selectedMonth = DateTime.now();
  Map<DateTime, List<_EventData>> _eventsByDate = {};

  void _updateEvents(List<RecurringTransaction> recurringTransactions) {
    _eventsByDate.clear();

    final today = DateTime.now();
    final endDate = today.add(Duration(days: widget.daysToShow));

    for (var recurring in recurringTransactions) {
      if (!recurring.isActive) continue;

      // Get next occurrence
      var nextDate = recurring.getNextOccurrenceDate();

      // Collect all occurrences within the date range
      while (nextDate != null && nextDate.isBefore(endDate)) {
        final dateOnly = DateTime(nextDate.year, nextDate.month, nextDate.day);
        final todayOnly = DateTime(today.year, today.month, today.day);

        // Only include future dates (or today)
        if (!dateOnly.isBefore(todayOnly)) {
          _eventsByDate.putIfAbsent(dateOnly, () => []).add(
            _EventData(
              title: recurring.title,
              amount: recurring.amount,
              type: recurring.type,
              category: recurring.category,
              recurringTransaction: recurring,
            ),
          );
        }

        // Calculate next occurrence
        if (recurring.recurrenceType == RecurrenceType.daily) {
          nextDate = nextDate.add(Duration(days: recurring.recurrenceValue));
        } else {
          // Monthly
          int nextMonth = nextDate.month + 1;
          int nextYear = nextDate.year;
          if (nextMonth > 12) {
            nextMonth = 1;
            nextYear++;
          }

          try {
            nextDate = DateTime(nextYear, nextMonth, recurring.recurrenceValue);
            if (nextDate.day != recurring.recurrenceValue) {
              nextDate = DateTime(nextYear, nextMonth + 1, 0);
            }
          } catch (e) {
            nextDate = DateTime(nextYear, nextMonth + 1, 0);
          }
        }

        // Check end date
        if (recurring.endDate != null && nextDate.isAfter(recurring.endDate!)) {
          break;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<RecurringTransactionProvider>(
      builder: (context, provider, child) {
        final activeRecurring = provider.activeRecurringTransactions;

        // Update events when recurring transactions change
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _updateEvents(activeRecurring);
          if (mounted) setState(() {});
        });

        if (activeRecurring.isEmpty) {
          return Card(
            elevation: 2,
            margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RecurringTransactionsScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 24,
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No Recurring Transactions',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap to add',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RecurringTransactionsScreen(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Upcoming',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 12,
                        color: theme.colorScheme.onSurface.withOpacity(0.5),
                      ),
                    ],
                  ),
                ),
                // Month Header with selector button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('MMMM yyyy').format(_selectedMonth),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                          letterSpacing: -0.3,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showMonthPicker(context, theme),
                        icon: Icon(
                          Icons.calendar_month,
                          size: 20,
                          color: theme.colorScheme.primary,
                        ),
                        tooltip: 'Select month',
                        padding: const EdgeInsets.all(8.0),
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                      ),
                    ],
                  ),
                ),
                // Calendar Grid
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: _buildCalendarGrid(theme),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCalendarGrid(ThemeData theme) {
    final firstDay = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final lastDay = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
    final firstDayOfWeek = firstDay.weekday; // 1 = Monday, 7 = Sunday
    final daysInMonth = lastDay.day;
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    // Weekday headers
    final weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Weekday headers
        Row(
          children: weekDays.map((day) {
            return Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Text(
                    day,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 4),
        // Calendar days
        ...List.generate((daysInMonth + firstDayOfWeek - 1) ~/ 7 + 1, (weekIndex) {
          return Row(
            children: List.generate(7, (dayIndex) {
              final dayNumber = weekIndex * 7 + dayIndex - firstDayOfWeek + 2;
              
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                // Empty cell for days outside the month
                return Expanded(child: const SizedBox());
              }
              
              final date = DateTime(_selectedMonth.year, _selectedMonth.month, dayNumber);
              final dateOnly = DateTime(date.year, date.month, date.day);
              final isToday = dateOnly.isAtSameMomentAs(todayOnly);
              final isPast = dateOnly.isBefore(todayOnly);
              final events = _eventsByDate[dateOnly] ?? [];
              
              // Count income and expense events
              int incomeCount = 0;
              int expenseCount = 0;
              for (var event in events) {
                if (event.type == TransactionType.income) {
                  incomeCount++;
                } else {
                  expenseCount++;
                }
              }
              
              return Expanded(
                child: _buildDayCell(
                  theme,
                  dayNumber,
                  isToday,
                  isPast,
                  incomeCount,
                  expenseCount,
                  events,
                  date,
                ),
              );
            }),
          );
        }),
      ],
    );
  }

  Widget _buildDayCell(
    ThemeData theme,
    int dayNumber,
    bool isToday,
    bool isPast,
    int incomeCount,
    int expenseCount,
    List<_EventData> events,
    DateTime date,
  ) {
    // Determine cell color based on transaction types
    Color? cellBackgroundColor;
    Color? cellBorderColor;
    Color? textColor;
    
    if (events.isNotEmpty) {
      if (incomeCount > 0 && expenseCount > 0) {
        // Both income and expense - use a mixed color (purple/blue)
        cellBackgroundColor = Colors.purple.withOpacity(0.1);
        cellBorderColor = Colors.purple.withOpacity(0.3);
        textColor = Colors.purple.shade700;
      } else if (incomeCount > 0) {
        // Only income - green
        cellBackgroundColor = Colors.green.withOpacity(0.1);
        cellBorderColor = Colors.green.withOpacity(0.3);
        textColor = Colors.green.shade700;
      } else if (expenseCount > 0) {
        // Only expense - red
        cellBackgroundColor = Colors.red.withOpacity(0.1);
        cellBorderColor = Colors.red.withOpacity(0.3);
        textColor = Colors.red.shade700;
      }
    }
    
    return GestureDetector(
      onTap: events.isNotEmpty
          ? () => _showEventDetails(context, events, date, theme)
          : null,
      child: Container(
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: isToday
              ? theme.colorScheme.primaryContainer.withOpacity(0.5)
              : cellBackgroundColor ?? Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isToday
                ? theme.colorScheme.primary
                : cellBorderColor ?? Colors.transparent,
            width: isToday ? 1.5 : (events.isNotEmpty ? 1 : 0),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              dayNumber.toString(),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                fontWeight: isToday || events.isNotEmpty
                    ? FontWeight.w600
                    : FontWeight.normal,
                color: isPast
                    ? theme.colorScheme.onSurface.withOpacity(0.4)
                    : isToday
                        ? theme.colorScheme.onPrimaryContainer
                        : textColor ?? theme.colorScheme.onSurface,
              ),
            ),
            if (events.isNotEmpty) ...[
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (incomeCount > 0)
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                  if (incomeCount > 0 && expenseCount > 0) const SizedBox(width: 2),
                  if (expenseCount > 0)
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showMonthPicker(BuildContext context, ThemeData theme) {
    final now = DateTime.now();
    final currentYear = now.year;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Select Month',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Year selector
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  _selectedMonth.year.toString(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Month grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 2.5,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  final month = index + 1;
                  final monthDate = DateTime(_selectedMonth.year, month);
                  final isSelected = _selectedMonth.month == month;
                  final isCurrentMonth = now.month == month && now.year == _selectedMonth.year;
                  
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedMonth = monthDate;
                      });
                      Navigator.pop(context);
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primaryContainer
                            : isCurrentMonth
                                ? theme.colorScheme.surfaceVariant
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          DateFormat('MMM').format(monthDate),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                            color: isSelected
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              // Year navigation buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedMonth = DateTime(_selectedMonth.year - 1, _selectedMonth.month);
                      });
                    },
                    icon: Icon(
                      Icons.chevron_left,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedMonth = DateTime(currentYear, now.month);
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('Current Month'),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _selectedMonth = DateTime(_selectedMonth.year + 1, _selectedMonth.month);
                      });
                    },
                    icon: Icon(
                      Icons.chevron_right,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showEventDetails(
    BuildContext context,
    List<_EventData> events,
    DateTime date,
    ThemeData theme,
  ) {
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          DateFormat('MMMM d, yyyy').format(date),
          style: theme.textTheme.titleMedium,
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              return ListTile(
                leading: Icon(
                  Transaction.getCategoryIcon(event.category),
                  color: event.type == TransactionType.income
                      ? Colors.green
                      : Colors.red,
                ),
                title: Text(event.title),
                trailing: Text(
                  currencyFormat.format(event.amount),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: event.type == TransactionType.income
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _EventData {
  final String title;
  final double amount;
  final TransactionType type;
  final TransactionCategory category;
  final RecurringTransaction recurringTransaction;

  _EventData({
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.recurringTransaction,
  });
}
