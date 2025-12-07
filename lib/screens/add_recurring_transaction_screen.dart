import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:budgeting_app/models/transaction.dart';
import 'package:budgeting_app/models/recurring_transaction.dart';
import 'package:budgeting_app/providers/recurring_transaction_provider.dart';
import 'package:budgeting_app/providers/auth_provider.dart';
import 'package:budgeting_app/widgets/recurrence_calendar.dart';
import 'package:budgeting_app/data/subscription_templates.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/providers/budget_provider.dart';
import 'package:flutter/foundation.dart';

class AddRecurringTransactionScreen extends StatefulWidget {
  final RecurringTransaction? recurringTransaction; // For editing
  final SubscriptionTemplate? initialTemplate; // For quick add from template

  const AddRecurringTransactionScreen({
    super.key,
    this.recurringTransaction,
    this.initialTemplate,
  });

  @override
  State<AddRecurringTransactionScreen> createState() =>
      _AddRecurringTransactionScreenState();
}

class _AddRecurringTransactionScreenState
    extends State<AddRecurringTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _recurrenceValueController = TextEditingController();

  TransactionType _selectedType = TransactionType.expense;
  TransactionCategory _selectedCategory = TransactionCategory.food;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  RecurrenceType _recurrenceType = RecurrenceType.monthly;
  bool _hasEndDate = false;

  bool get isEditing => widget.recurringTransaction != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _loadRecurringTransaction();
    } else if (widget.initialTemplate != null) {
      _loadFromTemplate();
    } else {
      _updateCategoryForType();
    }
  }

  void _loadFromTemplate() {
    final template = widget.initialTemplate!;
    final rt = template.toRecurringTransaction();
    _titleController.text = rt.title;
    _amountController.text = rt.amount.toString();
    _noteController.text = rt.note ?? '';
    _selectedType = rt.type;
    _selectedCategory = rt.category;
    _startDate = rt.startDate;
    _endDate = rt.endDate;
    _hasEndDate = rt.endDate != null;
    _recurrenceType = rt.recurrenceType;
    _recurrenceValueController.text = rt.recurrenceValue.toString();
    _updateCategoryForType();
  }

  void _loadRecurringTransaction() {
    final rt = widget.recurringTransaction!;
    _titleController.text = rt.title;
    _amountController.text = rt.amount.toString();
    _noteController.text = rt.note ?? '';
    _selectedType = rt.type;
    _selectedCategory = rt.category;
    _startDate = rt.startDate;
    _endDate = rt.endDate;
    _hasEndDate = rt.endDate != null;
    _recurrenceType = rt.recurrenceType;
    _recurrenceValueController.text = rt.recurrenceValue.toString();
    _updateCategoryForType();
  }

  void _updateCategoryForType() {
    final availableCategories = Transaction.getCategoriesForType(_selectedType);
    if (!availableCategories.contains(_selectedCategory)) {
      setState(() {
        _selectedCategory = availableCategories.first;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _recurrenceValueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Recurring Transaction' : 'Add Recurring Transaction'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Transaction Type Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Transaction Type',
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: TransactionType.values.map((type) {
                        final isSelected = _selectedType == type;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedType = type;
                                _updateCategoryForType();
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primary.withOpacity(0.1)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : Colors.grey.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                type == TransactionType.income ? 'Income' : 'Expense',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : null,
                                  fontWeight:
                                      isSelected ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Title Field
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g., Paycheck, Rent, Netflix',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Amount Field
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: 'Amount',
                hintText: '0.00',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an amount';
                }
                // Clean the string and try to parse (remove currency symbols, commas, spaces)
                final cleaned = value.trim().replaceAll(RegExp(r'[^\d.]'), '');
                final amount = double.tryParse(cleaned);
                if (amount == null || amount <= 0) {
                  return 'Please enter a valid amount';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            // Category Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Category',
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<TransactionCategory>(
                      value: _selectedCategory,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      items: Transaction.getCategoriesForType(_selectedType).map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Row(
                            children: [
                              Icon(Transaction.getCategoryIcon(category, type: _selectedType)),
                              const SizedBox(width: 8),
                              Text(Transaction.getCategoryName(category, type: _selectedType)),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedCategory = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Recurrence Calendar Widget
            RecurrenceCalendar(
              recurrenceType: _recurrenceType,
              recurrenceValue: int.tryParse(_recurrenceValueController.text) ?? (_recurrenceType == RecurrenceType.monthly ? _startDate.day : 7),
              startDate: _startDate,
              endDate: _endDate,
              transactionType: _selectedType,
              onRecurrenceTypeChanged: (type) {
                setState(() {
                  _recurrenceType = type;
                  if (type == RecurrenceType.monthly) {
                    _recurrenceValueController.text = _startDate.day.toString();
                  } else {
                    _recurrenceValueController.text = '7';
                  }
                });
              },
              onRecurrenceValueChanged: (value) {
                setState(() {
                  _recurrenceValueController.text = value.toString();
                });
              },
              onStartDateChanged: (date) {
                setState(() {
                  _startDate = date;
                  if (_recurrenceType == RecurrenceType.monthly) {
                    _recurrenceValueController.text = date.day.toString();
                  }
                });
              },
              onEndDateChanged: (date) {
                setState(() {
                  _endDate = date;
                });
              },
            ),

            const SizedBox(height: 16),

            // End Date Toggle
            CheckboxListTile(
              title: const Text('Set End Date'),
              value: _hasEndDate,
              onChanged: (value) {
                setState(() {
                  _hasEndDate = value ?? false;
                  if (!_hasEndDate) {
                    _endDate = null;
                  }
                });
              },
            ),

            // End Date Picker (if enabled)
            if (_hasEndDate) ...[
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'End Date',
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        leading: const Icon(Icons.event_busy),
                        title: Text(_endDate != null
                            ? DateFormat('MMM dd, yyyy').format(_endDate!)
                            : 'Select end date'),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: _selectEndDate,
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Note Field
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Note (Optional)',
                hintText: 'Add a note about this recurring transaction',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
            ),

            const SizedBox(height: 32),

            // Save Button
            ElevatedButton(
              onPressed: _saveRecurringTransaction,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(isEditing ? 'Update Recurring Transaction' : 'Save Recurring Transaction'),
            ),
          ],
        ),
      ),
    );
  }


  Future<void> _selectEndDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate.add(const Duration(days: 365)),
      firstDate: _startDate,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
      });
    }
  }

  void _saveRecurringTransaction() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = context.read<AuthProvider>();
    if (!authProvider.isAuthenticated) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please sign in to save recurring transactions.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Parse amount - clean the string first (remove currency symbols, commas, spaces)
    final amountText = _amountController.text.trim().replaceAll(RegExp(r'[^\d.]'), '');
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid amount'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Parse recurrence value
    final recurrenceValueText = _recurrenceValueController.text.trim();
    final recurrenceValue = int.tryParse(recurrenceValueText);
    if (recurrenceValue == null || recurrenceValue <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid recurrence value'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final recurringTransaction = RecurringTransaction(
      id: widget.recurringTransaction?.id,
      title: _titleController.text.trim(),
      amount: amount,
      type: _selectedType,
      category: _selectedCategory,
      startDate: _startDate,
      endDate: _hasEndDate ? _endDate : null,
      recurrenceType: _recurrenceType,
      recurrenceValue: recurrenceValue,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      isActive: widget.recurringTransaction?.isActive ?? true,
      lastProcessedDate: widget.recurringTransaction?.lastProcessedDate,
      updatedAt: isEditing ? DateTime.now() : null,
    );

    final provider = context.read<RecurringTransactionProvider>();
    final success = isEditing
        ? await provider.updateRecurringTransaction(recurringTransaction)
        : await provider.addRecurringTransaction(recurringTransaction);

    if (mounted) {
      if (success) {
        // After successfully saving, check if we should create a transaction immediately
        if (!isEditing && _shouldCreateTransactionNow(recurringTransaction)) {
          try {
            final budgetProvider = context.read<BudgetProvider>();
            final today = DateTime.now();
            final transactionDate = DateTime(today.year, today.month, today.day);
            
            // Create the transaction for today
            final transaction = recurringTransaction.toTransaction(date: transactionDate);
            await budgetProvider.addTransaction(transaction);
            
            // Update the recurring transaction with lastProcessedDate to prevent duplicates
            final updatedRecurring = recurringTransaction.copyWith(
              lastProcessedDate: transactionDate,
            );
            await provider.updateRecurringTransaction(updatedRecurring);
            
            if (mounted) {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Recurring transaction added and processed for today'),
                  backgroundColor: Colors.green,
                ),
              );
            }
            return; // Exit early since we already navigated
          } catch (e) {
            debugPrint('Error creating immediate transaction: $e');
            // Continue to show success message even if immediate processing fails
          }
        }
        
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing
                ? 'Recurring transaction updated successfully'
                : 'Recurring transaction added successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Failed to save recurring transaction'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  bool _shouldCreateTransactionNow(RecurringTransaction rt) {
    if (!rt.isActive) return false;
    
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final startDate = DateTime(rt.startDate.year, rt.startDate.month, rt.startDate.day);
    
    // Check if start date is today or in the past
    if (startDate.isAfter(todayDate)) return false;
    
    // Check if we've already processed this transaction today
    if (rt.lastProcessedDate != null) {
      final lastProcessed = DateTime(
        rt.lastProcessedDate!.year,
        rt.lastProcessedDate!.month,
        rt.lastProcessedDate!.day,
      );
      if (lastProcessed.isAtSameMomentAs(todayDate)) return false;
    }
    
    // For monthly: check if today matches the recurrence day
    if (rt.recurrenceType == RecurrenceType.monthly) {
      // Handle edge case where day doesn't exist in current month (e.g., Feb 31)
      final maxDayInMonth = DateTime(today.year, today.month + 1, 0).day;
      final targetDay = rt.recurrenceValue > maxDayInMonth ? maxDayInMonth : rt.recurrenceValue;
      
      // If start date is today, create it
      if (startDate.isAtSameMomentAs(todayDate)) {
        return true;
      }
      
      // If start date is in the past and today matches the recurrence day
      if (startDate.isBefore(todayDate) && today.day == targetDay) {
        return true;
      }
    }
    
    // For daily: check if today aligns with the recurrence pattern
    if (rt.recurrenceType == RecurrenceType.daily) {
      // If start date is today, create it
      if (startDate.isAtSameMomentAs(todayDate)) return true;
      
      // Otherwise, check if today is a multiple of recurrenceValue days from start
      final daysSinceStart = todayDate.difference(startDate).inDays;
      return daysSinceStart >= 0 && daysSinceStart % rt.recurrenceValue == 0;
    }
    
    return false;
  }
}

