import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:budgeting_app/providers/savings_budget_provider.dart';
import 'package:budgeting_app/models/savings_budget.dart';

class SavingsBudgetSettingsScreen extends StatefulWidget {
  const SavingsBudgetSettingsScreen({super.key});

  @override
  State<SavingsBudgetSettingsScreen> createState() => _SavingsBudgetSettingsScreenState();
}

class _SavingsBudgetSettingsScreenState extends State<SavingsBudgetSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _targetController = TextEditingController();
  bool _useDefault = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentSettings();
  }

  Future<void> _loadCurrentSettings() async {
    final provider = context.read<SavingsBudgetProvider>();
    final now = DateTime.now();
    
    // Load current month's budget and config
    await provider.loadSavingsBudget(now.year, now.month);
    await provider.loadSavingsBudgetConfig();
    
    if (mounted) {
      final currentBudget = provider.currentSavingsBudget;
      final config = provider.savingsBudgetConfig;
      
      if (currentBudget != null) {
        _targetController.text = currentBudget.monthlyTarget.toStringAsFixed(2);
        _useDefault = false;
      } else if (config != null && config.isActive) {
        _targetController.text = config.defaultMonthlyTarget.toStringAsFixed(2);
        _useDefault = true;
      }
      
      setState(() {});
    }
  }

  @override
  void dispose() {
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<SavingsBudgetProvider>();
    final target = double.tryParse(_targetController.text);
    
    if (target == null || target < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid savings target'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final now = DateTime.now();
    
    if (_useDefault) {
      // Save as default config
      final config = SavingsBudgetConfig(
        defaultMonthlyTarget: target,
        isActive: true,
      );
      
      final success = await provider.addSavingsBudgetConfig(config);
      
      if (mounted) {
        if (success) {
          // Also create/update current month's budget
          final budget = SavingsBudget(
            monthlyTarget: target,
            year: now.year,
            month: now.month,
          );
          await provider.addSavingsBudget(budget);
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Savings budget saved successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.error ?? 'Failed to save savings budget'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } else {
      // Save for current month only
      final budget = SavingsBudget(
        monthlyTarget: target,
        year: now.year,
        month: now.month,
      );
      
      final success = await provider.addSavingsBudget(budget);
      
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Savings budget saved successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(provider.error ?? 'Failed to save savings budget'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<SavingsBudgetProvider>();
    final now = DateTime.now();
    final monthName = DateFormat('MMMM yyyy').format(now);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings Budget'),
        elevation: 0,
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info Card
                    Card(
                      color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Set a monthly savings target. Your actual savings (income - expenses) will be tracked against this target.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Current Month Display
                    Text(
                      'Budget for $monthName',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Use Default Toggle
                    Card(
                      child: SwitchListTile(
                        title: const Text('Use as default monthly target'),
                        subtitle: const Text(
                          'Apply this target to all future months automatically',
                        ),
                        value: _useDefault,
                        onChanged: (value) {
                          setState(() {
                            _useDefault = value;
                          });
                        },
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Target Input
                    TextFormField(
                      controller: _targetController,
                      decoration: InputDecoration(
                        labelText: 'Monthly Savings Target',
                        hintText: '0.00',
                        prefixIcon: const Icon(Icons.savings),
                        suffixText: '\$',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a savings target';
                        }
                        final amount = double.tryParse(value);
                        if (amount == null || amount < 0) {
                          return 'Please enter a valid amount';
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _saveSettings,
                        icon: const Icon(Icons.save),
                        label: const Text('Save Savings Budget'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    
                    if (provider.currentSavingsBudget != null) ...[
                      const SizedBox(height: 24),
                      // Current Progress Info
                      Card(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Current Progress',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Target: ${NumberFormat.currency(symbol: '\$').format(provider.currentSavingsBudget!.monthlyTarget)}',
                                style: theme.textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'View your progress on the home screen',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}

