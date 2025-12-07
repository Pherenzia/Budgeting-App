import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/models/recurring_transaction.dart';
import 'package:budgeting_app/models/transaction.dart';

class RecurrenceCalendar extends StatefulWidget {
  final RecurrenceType recurrenceType;
  final int recurrenceValue;
  final DateTime startDate;
  final DateTime? endDate;
  final TransactionType transactionType;
  final ValueChanged<RecurrenceType> onRecurrenceTypeChanged;
  final ValueChanged<int> onRecurrenceValueChanged;
  final ValueChanged<DateTime> onStartDateChanged;
  final ValueChanged<DateTime?> onEndDateChanged;

  const RecurrenceCalendar({
    super.key,
    required this.recurrenceType,
    required this.recurrenceValue,
    required this.startDate,
    this.endDate,
    required this.transactionType,
    required this.onRecurrenceTypeChanged,
    required this.onRecurrenceValueChanged,
    required this.onStartDateChanged,
    required this.onEndDateChanged,
  });

  @override
  State<RecurrenceCalendar> createState() => _RecurrenceCalendarState();
}

class _RecurrenceCalendarState extends State<RecurrenceCalendar> {
  late DateTime _displayedMonth;
  late RecurrenceType _recurrenceType;
  late int _recurrenceValue;
  late DateTime _startDate;
  DateTime? _endDate;
  bool _showDailyCalendar = false;
  bool _showMonthlyCalendar = false;

  @override
  void initState() {
    super.initState();
    _displayedMonth = DateTime(widget.startDate.year, widget.startDate.month);
    _recurrenceType = widget.recurrenceType;
    _recurrenceValue = widget.recurrenceValue;
    _startDate = widget.startDate;
    _endDate = widget.endDate;
  }

  @override
  void didUpdateWidget(RecurrenceCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.startDate != oldWidget.startDate) {
      _startDate = widget.startDate;
      _displayedMonth = DateTime(_startDate.year, _startDate.month);
    }
    if (widget.recurrenceType != oldWidget.recurrenceType) {
      _recurrenceType = widget.recurrenceType;
    }
    if (widget.recurrenceValue != oldWidget.recurrenceValue) {
      _recurrenceValue = widget.recurrenceValue;
    }
    if (widget.endDate != oldWidget.endDate) {
      _endDate = widget.endDate;
    }
  }

  // Calculate future occurrences for preview
  List<DateTime> _getFutureOccurrences() {
    final occurrences = <DateTime>[];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(_startDate.year, _startDate.month, _startDate.day);
    final end = _endDate != null
        ? DateTime(_endDate!.year, _endDate!.month, _endDate!.day)
        : null;

    if (_recurrenceType == RecurrenceType.daily) {
      // Every X days
      DateTime current = start;
      int count = 0;
      while (count < 12 && (end == null || current.isBefore(end) || current.isAtSameMomentAs(end))) {
        if (current.isAfter(today.subtract(const Duration(days: 1)))) {
          occurrences.add(current);
          count++;
        }
        current = current.add(Duration(days: _recurrenceValue));
      }
    } else {
      // Monthly - every Xth of the month
      DateTime current = start;
      int count = 0;
      while (count < 12 && (end == null || current.isBefore(end) || current.isAtSameMomentAs(end))) {
        if (current.isAfter(today.subtract(const Duration(days: 1)))) {
          occurrences.add(current);
          count++;
        }
        
        // Move to next month
        int nextMonth = current.month + 1;
        int nextYear = current.year;
        if (nextMonth > 12) {
          nextMonth = 1;
          nextYear++;
        }
        
        // Handle day that doesn't exist in month (e.g., Feb 31)
        try {
          current = DateTime(nextYear, nextMonth, _recurrenceValue);
          if (current.day != _recurrenceValue) {
            // Day doesn't exist, use last day of month
            current = DateTime(nextYear, nextMonth + 1, 0);
          }
        } catch (e) {
          // If creation fails, use last day of month
          current = DateTime(nextYear, nextMonth + 1, 0);
        }
      }
    }

    return occurrences;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final occurrences = _getFutureOccurrences();
    final today = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Recurrence Type Selector - Options at same level, calendars below selected option
        Column(
          children: [
            // Both option buttons at the same level
            Row(
              children: [
                // Every X Days Option
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _recurrenceType = RecurrenceType.daily;
                          _showDailyCalendar = !_showDailyCalendar;
                          _showMonthlyCalendar = false; // Close other calendar
                          if (_recurrenceValue == 0 || _recurrenceValue < 1) {
                            _recurrenceValue = 7; // Default to weekly
                          }
                          widget.onRecurrenceTypeChanged(_recurrenceType);
                          widget.onRecurrenceValueChanged(_recurrenceValue);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                        decoration: BoxDecoration(
                          color: _recurrenceType == RecurrenceType.daily
                              ? theme.colorScheme.primaryContainer.withOpacity(0.3)
                              : theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _recurrenceType == RecurrenceType.daily
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline.withOpacity(0.2),
                            width: _recurrenceType == RecurrenceType.daily ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Every X Days',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: _recurrenceType == RecurrenceType.daily
                                    ? theme.colorScheme.primary
                                    : null,
                                fontWeight: _recurrenceType == RecurrenceType.daily
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                            if (_showDailyCalendar) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_up,
                                size: 16,
                                color: theme.colorScheme.primary,
                              ),
                            ] else if (_recurrenceType == RecurrenceType.daily) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down,
                                size: 16,
                                color: theme.colorScheme.primary,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Monthly Option
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _recurrenceType = RecurrenceType.monthly;
                          _showMonthlyCalendar = !_showMonthlyCalendar;
                          _showDailyCalendar = false; // Close other calendar
                          if (_recurrenceType != RecurrenceType.monthly || _recurrenceValue == 0) {
                            _recurrenceValue = _startDate.day;
                          }
                          widget.onRecurrenceTypeChanged(_recurrenceType);
                          widget.onRecurrenceValueChanged(_recurrenceValue);
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                        decoration: BoxDecoration(
                          color: _recurrenceType == RecurrenceType.monthly
                              ? theme.colorScheme.primaryContainer.withOpacity(0.3)
                              : theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _recurrenceType == RecurrenceType.monthly
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline.withOpacity(0.2),
                            width: _recurrenceType == RecurrenceType.monthly ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Monthly',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: _recurrenceType == RecurrenceType.monthly
                                    ? theme.colorScheme.primary
                                    : null,
                                fontWeight: _recurrenceType == RecurrenceType.monthly
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                            if (_showMonthlyCalendar) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_up,
                                size: 16,
                                color: theme.colorScheme.primary,
                              ),
                            ] else if (_recurrenceType == RecurrenceType.monthly) ...[
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_down,
                                size: 16,
                                color: theme.colorScheme.primary,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            // Calendars appear below - only one visible at a time, taking up half width
            if (_showDailyCalendar || _showMonthlyCalendar) ...[
              const SizedBox(height: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Daily Calendar Dropdown - takes up half width
                    if (_showDailyCalendar)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 4.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: theme.colorScheme.primary.withOpacity(0.3),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.shadow.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Select Dates',
                                      style: theme.textTheme.labelLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    IconButton(
                                      iconSize: 18,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                                      icon: Icon(
                                        Icons.close,
                                        size: 18,
                                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _showDailyCalendar = false;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Daily Pattern Calendar
                                _buildCompactCalendar(
                                  theme,
                                  RecurrenceType.daily,
                                  true,
                                  today,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      // Empty space to keep alignment
                      const Expanded(child: SizedBox()),
                    
                    // Monthly Calendar Dropdown - takes up half width
                    if (_showMonthlyCalendar)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: theme.colorScheme.primary.withOpacity(0.3),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.shadow.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Select Dates',
                                      style: theme.textTheme.labelLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    IconButton(
                                      iconSize: 18,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                                      icon: Icon(
                                        Icons.close,
                                        size: 18,
                                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _showMonthlyCalendar = false;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                // Monthly Pattern Calendar
                                _buildCompactCalendar(
                                  theme,
                                  RecurrenceType.monthly,
                                  true,
                                  today,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      // Empty space to keep alignment
                      const Expanded(child: SizedBox()),
                  ],
                ),
              ),
            ],
          ],
        ),

        const SizedBox(height: 12),

        // Recurrence Value Input (for daily pattern) - Compact
        if (_recurrenceType == RecurrenceType.daily)
          Row(
            children: [
              Icon(
                Icons.repeat,
                size: 18,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: _recurrenceValue.toString(),
                  decoration: InputDecoration(
                    labelText: 'Repeat every',
                    hintText: '7 days',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  style: theme.textTheme.bodyMedium,
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final days = int.tryParse(value);
                    if (days != null && days > 0) {
                      setState(() {
                        _recurrenceValue = days;
                        widget.onRecurrenceValueChanged(_recurrenceValue);
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'days',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),

        const SizedBox(height: 12),

        // Start Date Selection - Compact
        Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: 18,
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: _startDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null && picked != _startDate) {
                    setState(() {
                      _startDate = picked;
                      if (_recurrenceType == RecurrenceType.monthly) {
                        _recurrenceValue = picked.day;
                        widget.onRecurrenceValueChanged(_recurrenceValue);
                      }
                      widget.onStartDateChanged(_startDate);
                      _displayedMonth = DateTime(_startDate.year, _startDate.month);
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: theme.colorScheme.outline.withOpacity(0.2),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    DateFormat('MMM d, yyyy').format(_startDate),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Preview of Future Occurrences - Compact
        Container(
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.preview,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Next occurrences',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (occurrences.isEmpty)
                Text(
                  'No future occurrences',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: occurrences.take(4).map((date) {
                    final isToday = date.isAtSameMomentAs(
                      DateTime(today.year, today.month, today.day),
                    );
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isToday
                            ? theme.colorScheme.primary.withOpacity(0.2)
                            : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(6),
                        border: isToday
                            ? Border.all(
                                color: theme.colorScheme.primary,
                                width: 1,
                              )
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isToday)
                            Icon(
                              Icons.today,
                              size: 12,
                              color: theme.colorScheme.primary,
                            ),
                          if (isToday) const SizedBox(width: 4),
                          Text(
                            isToday
                                ? 'Today'
                                : DateFormat('MMM d').format(date),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: isToday ? FontWeight.w600 : FontWeight.normal,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              if (occurrences.length > 4)
                Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    '+${occurrences.length - 4} more',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCompactCalendar(
    ThemeData theme,
    RecurrenceType patternType,
    bool isSelected,
    DateTime today,
  ) {
    final firstDay = DateTime(_displayedMonth.year, _displayedMonth.month, 1);
    final lastDay = DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0);
    final firstDayOfWeek = firstDay.weekday;
    final daysInMonth = lastDay.day;

    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: isSelected
            ? theme.colorScheme.primaryContainer.withOpacity(0.2)
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.outline.withOpacity(0.2),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Month Header with selector button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMMM yyyy').format(_displayedMonth),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    letterSpacing: -0.3,
                  ),
                ),
                IconButton(
                  onPressed: () => _showMonthPicker(context, theme),
                  icon: Icon(
                    Icons.calendar_month,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  tooltip: 'Select month',
                  padding: const EdgeInsets.all(6.0),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          // Compact Calendar Grid
          _buildCompactCalendarGrid(
            theme,
            patternType,
            firstDayOfWeek,
            daysInMonth,
            today,
          ),
        ],
      ),
    );
  }

  Widget _buildCompactCalendarGrid(
    ThemeData theme,
    RecurrenceType patternType,
    int firstDayOfWeek,
    int daysInMonth,
    DateTime today,
  ) {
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
              
              final date = DateTime(_displayedMonth.year, _displayedMonth.month, dayNumber);
              final dateOnly = DateTime(date.year, date.month, date.day);
              final todayOnly = DateTime(today.year, today.month, today.day);
              final isToday = dateOnly.isAtSameMomentAs(todayOnly);
              final isPast = dateOnly.isBefore(todayOnly);
              
              // Calculate if this date is an occurrence for the given pattern type
              bool isOccurrence = false;
              if (patternType == RecurrenceType.daily) {
                final start = DateTime(_startDate.year, _startDate.month, _startDate.day);
                final daysSinceStart = dateOnly.difference(start).inDays;
                isOccurrence = daysSinceStart >= 0 && daysSinceStart % _recurrenceValue == 0;
              } else {
                isOccurrence = dateOnly.day == _recurrenceValue;
              }
              
              final isStartDate = dateOnly.isAtSameMomentAs(
                DateTime(_startDate.year, _startDate.month, _startDate.day),
              );
              
              return Expanded(
                child: _buildDayCell(
                  theme,
                  dayNumber,
                  isToday,
                  isPast,
                  isOccurrence,
                  isStartDate,
                  date,
                  patternType,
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
    bool isOccurrence,
    bool isStartDate,
    DateTime date,
    RecurrenceType patternType,
  ) {
    // Determine cell color based on transaction type for occurrence dates
    Color? occurrenceBackgroundColor;
    Color? occurrenceBorderColor;
    Color? occurrenceTextColor;
    
    if (isOccurrence && !isPast) {
      if (widget.transactionType == TransactionType.income) {
        // Income - green
        occurrenceBackgroundColor = Colors.green.withOpacity(0.1);
        occurrenceBorderColor = Colors.green.withOpacity(0.3);
        occurrenceTextColor = Colors.green.shade700;
      } else {
        // Expense - red
        occurrenceBackgroundColor = Colors.red.withOpacity(0.1);
        occurrenceBorderColor = Colors.red.withOpacity(0.3);
        occurrenceTextColor = Colors.red.shade700;
      }
    }
    
    return GestureDetector(
      onTap: () {
        setState(() {
          widget.onStartDateChanged(date);
          _startDate = date;
          
          if (patternType == RecurrenceType.monthly) {
            _recurrenceValue = dayNumber;
            widget.onRecurrenceValueChanged(_recurrenceValue);
          }
          
          if (date.month != _displayedMonth.month || date.year != _displayedMonth.year) {
            _displayedMonth = DateTime(date.year, date.month);
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.all(2),
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: isToday
              ? theme.colorScheme.primaryContainer.withOpacity(0.5)
              : occurrenceBackgroundColor ?? Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: isToday
                ? theme.colorScheme.primary
                : occurrenceBorderColor ?? Colors.transparent,
            width: isToday ? 1.5 : (isOccurrence && !isPast ? 1 : 0),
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
                fontWeight: isToday || (isOccurrence && !isPast)
                    ? FontWeight.w600
                    : FontWeight.normal,
                color: isPast
                    ? theme.colorScheme.onSurface.withOpacity(0.4)
                    : isToday
                        ? theme.colorScheme.onPrimaryContainer
                        : occurrenceTextColor ?? theme.colorScheme.onSurface,
              ),
            ),
            if (isStartDate) ...[
              const SizedBox(height: 2),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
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
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  _displayedMonth.year.toString(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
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
                  final monthDate = DateTime(_displayedMonth.year, month);
                  final isSelected = _displayedMonth.month == month;
                  final isCurrentMonth = now.month == month && now.year == _displayedMonth.year;
                  
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _displayedMonth = monthDate;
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _displayedMonth = DateTime(_displayedMonth.year - 1, _displayedMonth.month);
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
                        _displayedMonth = DateTime(currentYear, now.month);
                      });
                      Navigator.pop(context);
                    },
                    child: const Text('Current Month'),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _displayedMonth = DateTime(_displayedMonth.year + 1, _displayedMonth.month);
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

}


