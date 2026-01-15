import 'package:flutter/foundation.dart';
import 'package:budgeting_app/models/savings_goal.dart';
import 'package:budgeting_app/services/savings_goal_service.dart';

class SavingsGoalProvider with ChangeNotifier {
  final SavingsGoalService _service = SavingsGoalService();
  
  List<SavingsGoal> _savingsGoals = [];
  bool _isLoading = false;

  List<SavingsGoal> get savingsGoals => _savingsGoals;
  List<SavingsGoal> get activeGoals => _savingsGoals.where((g) => !g.isCompleted).toList();
  List<SavingsGoal> get completedGoals => _savingsGoals.where((g) => g.isCompleted).toList();
  bool get isLoading => _isLoading;
  
  double get totalTargetAmount => _savingsGoals.fold(0.0, (sum, g) => sum + g.targetAmount);
  double get totalCurrentAmount => _savingsGoals.fold(0.0, (sum, g) => sum + g.currentAmount);

  // Load all savings goals
  Future<void> loadSavingsGoals() async {
    _setLoading(true);
    try {
      _savingsGoals = await _service.getSavingsGoals();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading savings goals: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Add savings goal
  Future<bool> addSavingsGoal(SavingsGoal goal) async {
    _setLoading(true);
    try {
      final success = await _service.addSavingsGoal(goal);
      if (success) {
        await loadSavingsGoals();
      }
      return success;
    } catch (e) {
      debugPrint('Error adding savings goal: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update goal progress
  Future<bool> updateGoalProgress(String goalId, double newAmount) async {
    try {
      final success = await _service.updateGoalProgress(goalId, newAmount);
      if (success) {
        await loadSavingsGoals();
      }
      return success;
    } catch (e) {
      debugPrint('Error updating goal progress: $e');
      return false;
    }
  }

  // Add amount to goal
  Future<bool> addToGoal(String goalId, double amount) async {
    try {
      final success = await _service.addToGoal(goalId, amount);
      if (success) {
        await loadSavingsGoals();
      }
      return success;
    } catch (e) {
      debugPrint('Error adding to goal: $e');
      return false;
    }
  }

  // Delete savings goal
  Future<bool> deleteSavingsGoal(String goalId) async {
    try {
      final success = await _service.deleteSavingsGoal(goalId);
      if (success) {
        await loadSavingsGoals();
      }
      return success;
    } catch (e) {
      debugPrint('Error deleting savings goal: $e');
      return false;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearAllData() {
    _savingsGoals = [];
    notifyListeners();
  }
}




