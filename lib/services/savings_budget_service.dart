import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budgeting_app/models/savings_budget.dart';
import 'package:budgeting_app/services/encryption_service.dart';

class SavingsBudgetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final EncryptionService _encryptionService = EncryptionService();
  
  // Fields to encrypt in savings budgets
  static const List<String> _encryptedBudgetFields = ['targetAmount', 'actualSavings'];
  static const List<String> _encryptedConfigFields = ['defaultMonthlyTarget'];

  String? get userId => _auth.currentUser?.uid;
  bool get isAuthenticated => _auth.currentUser != null;

  // Add or update savings budget for a specific month
  Future<bool> addSavingsBudget(SavingsBudget budget) async {
    if (!isAuthenticated) {
      debugPrint('User not authenticated');
      return false;
    }
    try {
      final data = budget.toMap();
      // Encrypt sensitive fields if encryption is initialized
      final encryptedData = _encryptionService.isInitialized
          ? _encryptionService.encryptMap(data, _encryptedBudgetFields)
          : data;
      
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_budgets')
          .doc(budget.id)
          .set(encryptedData);
      return true;
    } catch (e) {
      debugPrint('Error adding savings budget: $e');
      return false;
    }
  }

  // Get savings budget for a specific month
  Future<SavingsBudget?> getSavingsBudget(int year, int month) async {
    if (!isAuthenticated) {
      return null;
    }
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_budgets')
          .where('year', isEqualTo: year)
          .where('month', isEqualTo: month)
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isEmpty) {
        return null;
      }
      
      final data = querySnapshot.docs.first.data();
      // Decrypt data if encrypted
      final decryptedData = _encryptionService.isInitialized
          ? _encryptionService.decryptMap(data)
          : data;
      
      return SavingsBudget.fromMap(decryptedData);
    } catch (e) {
      debugPrint('Error getting savings budget: $e');
      return null;
    }
  }

  // Get savings budget config (default recurring target)
  Future<SavingsBudgetConfig?> getSavingsBudgetConfig() async {
    if (!isAuthenticated) {
      return null;
    }
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_budget_configs')
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isEmpty) {
        return null;
      }
      
      final data = querySnapshot.docs.first.data();
      // Decrypt data if encrypted
      final decryptedData = _encryptionService.isInitialized
          ? _encryptionService.decryptMap(data)
          : data;
      
      return SavingsBudgetConfig.fromMap(decryptedData);
    } catch (e) {
      debugPrint('Error getting savings budget config: $e');
      return null;
    }
  }

  // Add or update savings budget config
  Future<bool> addSavingsBudgetConfig(SavingsBudgetConfig config) async {
    if (!isAuthenticated) {
      debugPrint('User not authenticated');
      return false;
    }
    try {
      // Get existing config to update or create new
      final existing = await getSavingsBudgetConfig();
      final configId = existing?.id ?? config.id;
      
      final data = config.copyWith(id: configId).toMap();
      // Encrypt sensitive fields if encryption is initialized
      final encryptedData = _encryptionService.isInitialized
          ? _encryptionService.encryptMap(data, _encryptedConfigFields)
          : data;
      
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_budget_configs')
          .doc(configId)
          .set(encryptedData);
      return true;
    } catch (e) {
      debugPrint('Error adding savings budget config: $e');
      return false;
    }
  }

  // Delete savings budget
  Future<bool> deleteSavingsBudget(String id) async {
    if (!isAuthenticated) {
      return false;
    }
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('savings_budgets')
          .doc(id)
          .delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting savings budget: $e');
      return false;
    }
  }
}

