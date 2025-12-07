import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budgeting_app/models/savings_goal.dart';

class SavingsGoalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get userId => _auth.currentUser?.uid;
  bool get isAuthenticated => _auth.currentUser != null;

  // Add or update savings goal
  Future<bool> addSavingsGoal(SavingsGoal goal) async {
    if (!isAuthenticated) return false;
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_goals')
          .doc(goal.id)
          .set(goal.toMap());
      return true;
    } catch (e) {
      debugPrint('Error adding savings goal: $e');
      return false;
    }
  }

  // Get all savings goals
  Future<List<SavingsGoal>> getSavingsGoals() async {
    if (!isAuthenticated) return [];
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_goals')
          .orderBy('createdAt', descending: true)
          .get();
      
      return querySnapshot.docs
          .map((doc) => SavingsGoal.fromMap(doc.data()))
          .toList();
    } catch (e) {
      debugPrint('Error getting savings goals: $e');
      return [];
    }
  }

  // Get active (incomplete) savings goals
  Future<List<SavingsGoal>> getActiveSavingsGoals() async {
    final all = await getSavingsGoals();
    return all.where((g) => !g.isCompleted).toList();
  }

  // Update goal progress
  Future<bool> updateGoalProgress(String goalId, double newAmount) async {
    if (!isAuthenticated) return false;
    try {
      final goal = await getGoalById(goalId);
      if (goal == null) return false;
      
      final isCompleted = newAmount >= goal.targetAmount;
      
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_goals')
          .doc(goalId)
          .update({
        'currentAmount': newAmount,
        'isCompleted': isCompleted,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Error updating goal progress: $e');
      return false;
    }
  }

  // Add amount to goal
  Future<bool> addToGoal(String goalId, double amount) async {
    if (!isAuthenticated) return false;
    try {
      final goal = await getGoalById(goalId);
      if (goal == null) return false;
      
      final newAmount = (goal.currentAmount + amount).clamp(0.0, goal.targetAmount);
      return await updateGoalProgress(goalId, newAmount);
    } catch (e) {
      debugPrint('Error adding to goal: $e');
      return false;
    }
  }

  // Get goal by ID
  Future<SavingsGoal?> getGoalById(String goalId) async {
    if (!isAuthenticated) return null;
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_goals')
          .doc(goalId)
          .get();
      
      if (!doc.exists) return null;
      return SavingsGoal.fromMap(doc.data()!);
    } catch (e) {
      debugPrint('Error getting goal: $e');
      return null;
    }
  }

  // Delete savings goal
  Future<bool> deleteSavingsGoal(String goalId) async {
    if (!isAuthenticated) return false;
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_goals')
          .doc(goalId)
          .delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting savings goal: $e');
      return false;
    }
  }
}

