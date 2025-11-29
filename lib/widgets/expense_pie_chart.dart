import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/models/transaction.dart' as budget_transaction;

class ExpensePieChart extends StatefulWidget {
  final Map<budget_transaction.TransactionCategory, double> expensesByCategory;
  final Function(budget_transaction.TransactionCategory)? onCategoryTap;

  const ExpensePieChart({
    super.key,
    required this.expensesByCategory,
    this.onCategoryTap,
  });

  @override
  State<ExpensePieChart> createState() => _ExpensePieChartState();
}

class _ExpensePieChartState extends State<ExpensePieChart> {
  int? _pressedSectionIndex;
  bool _isPointerDown = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (widget.expensesByCategory.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              Icon(
                Icons.pie_chart,
                size: 48,
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'No expenses yet',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add some expenses to see your spending breakdown',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final totalExpenses = widget.expensesByCategory.values.fold(0.0, (sum, amount) => sum + amount);
    final chartData = _buildChartData(context, totalExpenses);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // Pie Chart with pointer event handling
            Listener(
              onPointerDown: (event) {
                setState(() {
                  _isPointerDown = true;
                });
              },
              onPointerUp: (event) {
                // Only navigate if pointer was down and we have a section
                if (_isPointerDown && _pressedSectionIndex != null && widget.onCategoryTap != null) {
                  final entries = widget.expensesByCategory.entries.toList();
                  if (_pressedSectionIndex! >= 0 && 
                      _pressedSectionIndex! < entries.length) {
                    widget.onCategoryTap!(entries[_pressedSectionIndex!].key);
                  }
                }
                setState(() {
                  _isPointerDown = false;
                  _pressedSectionIndex = null;
                });
              },
              onPointerCancel: (event) {
                setState(() {
                  _isPointerDown = false;
                  _pressedSectionIndex = null;
                });
              },
              child: SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sections: chartData,
                    centerSpaceRadius: 40,
                    sectionsSpace: 2,
                    pieTouchData: PieTouchData(
                      enabled: true,
                      touchCallback: (FlTouchEvent event, pieTouchResponse) {
                        // Track which section is being touched (but don't navigate here)
                        if (pieTouchResponse != null &&
                            pieTouchResponse.touchedSection != null) {
                          final touchedSection = pieTouchResponse.touchedSection!;
                          if (!_isPointerDown) {
                            // Only update on hover (when pointer is not down)
                            setState(() {
                              _pressedSectionIndex = touchedSection.touchedSectionIndex;
                            });
                          } else {
                            // When pointer is down, track the section for click
                            setState(() {
                              _pressedSectionIndex = touchedSection.touchedSectionIndex;
                            });
                          }
                        } else {
                          // Clear when not touching any section
                          if (!_isPointerDown) {
                            setState(() {
                              _pressedSectionIndex = null;
                            });
                          }
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Legend
            _buildLegend(context, totalExpenses),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildChartData(BuildContext context, double totalExpenses) {
    final theme = Theme.of(context);
    final colors = [
      theme.colorScheme.primary,
      theme.colorScheme.secondary,
      theme.colorScheme.error,
      theme.colorScheme.tertiary,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.indigo,
    ];

    final entries = widget.expensesByCategory.entries.toList();
    final sections = <PieChartSectionData>[];

    for (int i = 0; i < entries.length; i++) {
      final entry = entries[i];
      final percentage = totalExpenses > 0 ? (entry.value / totalExpenses) * 100 : 0.0;
      
      sections.add(
        PieChartSectionData(
          color: colors[i % colors.length],
          value: entry.value,
          title: '${percentage.toStringAsFixed(1)}%',
          radius: 60,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    }

    return sections;
  }

  Widget _buildLegend(BuildContext context, double totalExpenses) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$');
    final colors = [
      theme.colorScheme.primary,
      theme.colorScheme.secondary,
      theme.colorScheme.error,
      theme.colorScheme.tertiary,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.indigo,
    ];

    final entries = widget.expensesByCategory.entries.toList();
    
    return Column(
      children: [
        // Total expenses
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Expenses',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
              Text(
                currencyFormat.format(totalExpenses),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Category legend
        ...entries.asMap().entries.map((entry) {
          final index = entry.key;
          final categoryEntry = entry.value;
          final percentage = totalExpenses > 0 ? (categoryEntry.value / totalExpenses) * 100 : 0.0;
          
          return InkWell(
            onTap: widget.onCategoryTap != null
                ? () => widget.onCategoryTap!(categoryEntry.key)
                : null,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
              child: Row(
                children: [
                  // Color indicator
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colors[index % colors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Category name
                  Expanded(
                    child: Text(
                      budget_transaction.Transaction.getCategoryName(categoryEntry.key),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  
                  // Amount and percentage
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        currencyFormat.format(categoryEntry.value),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}
