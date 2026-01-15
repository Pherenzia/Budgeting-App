import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:budgeting_app/models/savings_goal.dart';
import 'package:budgeting_app/providers/savings_goal_provider.dart';
import 'package:budgeting_app/widgets/savings_goal_card.dart';
import 'package:budgeting_app/screens/add_savings_goal_screen.dart';

class SavingsGoalsScreen extends StatefulWidget {
  const SavingsGoalsScreen({super.key});

  @override
  State<SavingsGoalsScreen> createState() => _SavingsGoalsScreenState();
}

class _SavingsGoalsScreenState extends State<SavingsGoalsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadGoals();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadGoals() async {
    final provider = context.read<SavingsGoalProvider>();
    await provider.loadSavingsGoals();
  }

  Future<void> _deleteGoal(SavingsGoal goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Savings Goal'),
        content: Text('Are you sure you want to delete "${goal.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final provider = context.read<SavingsGoalProvider>();
      final success = await provider.deleteSavingsGoal(goal.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Savings goal deleted successfully'
                  : 'Failed to delete savings goal',
            ),
            backgroundColor: success ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _updateGoalProgress(SavingsGoal goal) async {
    final amountController = TextEditingController(
      text: goal.currentAmount.toStringAsFixed(2),
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Progress: ${goal.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              decoration: const InputDecoration(
                labelText: 'Current Amount',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text);
              if (amount != null && amount >= 0) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final amount = double.tryParse(amountController.text);
      if (amount != null) {
        final provider = context.read<SavingsGoalProvider>();
        await provider.updateGoalProgress(goal.id, amount);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Progress updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings Goals'),
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: Consumer<SavingsGoalProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final activeGoals = provider.activeGoals;
          final completedGoals = provider.completedGoals;

          return TabBarView(
            controller: _tabController,
            children: [
              // Active Goals Tab
              activeGoals.isEmpty
                  ? _buildEmptyState(
                      context,
                      'No Active Goals',
                      'Create a savings goal to start tracking your progress!',
                      Icons.savings_outlined,
                    )
                  : RefreshIndicator(
                      onRefresh: _loadGoals,
                      child: Column(
                        children: [
                          // Summary Card
                          Container(
                            margin: const EdgeInsets.all(16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Total Progress',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Column(
                                      children: [
                                        Text(
                                          'Saved',
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: theme.colorScheme.onPrimaryContainer
                                                .withOpacity(0.7),
                                          ),
                                        ),
                                        Text(
                                          currencyFormat.format(provider.totalCurrentAmount),
                                          style: theme.textTheme.titleLarge?.copyWith(
                                            color: theme.colorScheme.onPrimaryContainer,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      children: [
                                        Text(
                                          'Target',
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: theme.colorScheme.onPrimaryContainer
                                                .withOpacity(0.7),
                                          ),
                                        ),
                                        Text(
                                          currencyFormat.format(provider.totalTargetAmount),
                                          style: theme.textTheme.titleLarge?.copyWith(
                                            color: theme.colorScheme.onPrimaryContainer,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Goals List
                          Expanded(
                            child: ListView.builder(
                              itemCount: activeGoals.length,
                              itemBuilder: (context, index) {
                                final goal = activeGoals[index];
                                return SavingsGoalCard(
                                  goal: goal,
                                  onTap: () => _updateGoalProgress(goal),
                                  onEdit: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => AddSavingsGoalScreen(goal: goal),
                                      ),
                                    );
                                  },
                                  onDelete: () => _deleteGoal(goal),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

              // Completed Goals Tab
              completedGoals.isEmpty
                  ? _buildEmptyState(
                      context,
                      'No Completed Goals',
                      'Complete your first savings goal to see it here!',
                      Icons.check_circle_outline,
                    )
                  : RefreshIndicator(
                      onRefresh: _loadGoals,
                      child: ListView.builder(
                        itemCount: completedGoals.length,
                        itemBuilder: (context, index) {
                          final goal = completedGoals[index];
                          return SavingsGoalCard(
                            goal: goal,
                            onEdit: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddSavingsGoalScreen(goal: goal),
                                ),
                              );
                            },
                            onDelete: () => _deleteGoal(goal),
                          );
                        },
                      ),
                    ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddSavingsGoalScreen(),
            ),
          ).then((_) => _loadGoals());
        },
        icon: const Icon(Icons.add),
        label: const Text('New Goal'),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    String title,
    String message,
    IconData icon,
  ) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: theme.colorScheme.onSurface.withOpacity(0.3),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}




