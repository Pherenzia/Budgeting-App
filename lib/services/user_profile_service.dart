import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:budgeting_app/models/user_profile.dart';
import 'package:budgeting_app/services/encryption_service.dart';

class UserProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final EncryptionService _encryptionService = EncryptionService();
  
  // Fields to encrypt in user profile
  static const List<String> _encryptedProfileFields = [
    'bio',
    'dateOfBirth',
    'monthlyBudget',
    'hourlyWage',
  ];

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Get user profile stream
  Stream<UserProfile?> getUserProfileStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) return null;
          try {
            final data = snapshot.data()!;
            // Decrypt data if encrypted
            final decryptedData = _encryptionService.isInitialized
                ? _encryptionService.decryptMap(data)
                : data;
            return UserProfile.fromMap(decryptedData);
          } catch (e) {
            debugPrint('Error parsing user profile: $e');
            return null;
          }
        });
  }

  // Get current user profile stream
  Stream<UserProfile?> getCurrentUserProfileStream() {
    if (currentUserId == null) {
      return Stream.value(null);
    }
    return getUserProfileStream(currentUserId!);
  }

  // Get user profile once
  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      
      if (!doc.exists) {
        return null;
      }
      
      final data = doc.data()!;
      // Decrypt data if encrypted
      final decryptedData = _encryptionService.isInitialized
          ? _encryptionService.decryptMap(data)
          : data;
      
      return UserProfile.fromMap(decryptedData);
    } catch (e) {
      debugPrint('Error getting user profile: $e');
      return null;
    }
  }

  // Create user profile
  Future<bool> createUserProfile(UserProfile profile) async {
    try {
      final data = profile.toMap();
      // Encrypt sensitive fields if encryption is initialized
      final encryptedData = _encryptionService.isInitialized
          ? _encryptionService.encryptMap(data, _encryptedProfileFields)
          : data;
      
      await _firestore
          .collection('users')
          .doc(profile.uid)
          .set(encryptedData);
      
      return true;
    } catch (e) {
      debugPrint('Error creating user profile: $e');
      return false;
    }
  }

  // Update user profile
  Future<bool> updateUserProfile(String uid, Map<String, dynamic> updates) async {
    try {
      // Add timestamp
      updates['updatedAt'] = FieldValue.serverTimestamp();
      
      // Encrypt sensitive fields if encryption is initialized
      final encryptedUpdates = _encryptionService.isInitialized
          ? _encryptionService.encryptMap(updates, _encryptedProfileFields)
          : updates;
      
      await _firestore
          .collection('users')
          .doc(uid)
          .update(encryptedUpdates);
      
      return true;
    } catch (e) {
      debugPrint('Error updating user profile: $e');
      return false;
    }
  }

  // Update display name
  Future<bool> updateDisplayName(String uid, String displayName) async {
    try {
      // Update Firestore
      await updateUserProfile(uid, {'displayName': displayName});
      
      // Update Firebase Auth profile
      await _auth.currentUser?.updateDisplayName(displayName);
      
      return true;
    } catch (e) {
      debugPrint('Error updating display name: $e');
      return false;
    }
  }

  // Update photo URL
  Future<bool> updatePhotoURL(String uid, String photoURL) async {
    try {
      // Update Firestore
      await updateUserProfile(uid, {'photoURL': photoURL});
      
      // Update Firebase Auth profile
      await _auth.currentUser?.updatePhotoURL(photoURL);
      
      return true;
    } catch (e) {
      debugPrint('Error updating photo URL: $e');
      return false;
    }
  }

  // Update bio
  Future<bool> updateBio(String uid, String bio) async {
    return await updateUserProfile(uid, {'bio': bio});
  }

  // Update currency preference (not encrypted - not sensitive)
  Future<bool> updateCurrency(String uid, String currency) async {
    return await updateUserProfile(uid, {'currency': currency});
  }

  // Update monthly budget (encrypted)
  Future<bool> updateMonthlyBudget(String uid, double budget) async {
    return await updateUserProfile(uid, {'monthlyBudget': budget});
  }

  // Update hourly wage (encrypted)
  Future<bool> updateHourlyWage(String uid, double? hourlyWage) async {
    return await updateUserProfile(uid, {'hourlyWage': hourlyWage});
  }

  // Update preferences
  Future<bool> updatePreferences(String uid, Map<String, dynamic> preferences) async {
    return await updateUserProfile(uid, {'preferences': preferences});
  }

  // Update date of birth (encrypted)
  Future<bool> updateDateOfBirth(String uid, DateTime dateOfBirth) async {
    return await updateUserProfile(uid, {
      'dateOfBirth': dateOfBirth.toIso8601String(),
    });
  }

  // Delete user profile
  Future<bool> deleteUserProfile(String uid) async {
    try {
      // Delete user's transactions
      final transactionsQuery = await _firestore
          .collection('users')
          .doc(uid)
          .collection('transactions')
          .get();
      
      final batch = _firestore.batch();
      for (var doc in transactionsQuery.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      
      // Delete user profile
      await _firestore.collection('users').doc(uid).delete();
      
      // Delete user from Firebase Auth
      await _auth.currentUser?.delete();
      
      return true;
    } catch (e) {
      debugPrint('Error deleting user profile: $e');
      return false;
    }
  }

  // Update last sign in
  Future<void> updateLastSignIn(String uid) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'lastSignIn': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Error updating last sign in: $e');
    }
  }

  // Create or update user profile from Firebase User
  Future<UserProfile?> createOrUpdateFromFirebaseUser(User user) async {
    try {
      final existingProfile = await getUserProfile(user.uid);
      
      if (existingProfile != null) {
        // Update existing profile
        await updateUserProfile(user.uid, {
          'email': user.email,
          'displayName': user.displayName,
          'photoURL': user.photoURL,
          'lastSignIn': FieldValue.serverTimestamp(),
        });
        
        return await getUserProfile(user.uid);
      } else {
        // Create new profile
        final newProfile = UserProfile(
          uid: user.uid,
          email: user.email,
          displayName: user.displayName,
          photoURL: user.photoURL,
          createdAt: DateTime.now(),
          lastSignIn: DateTime.now(),
        );
        
        await createUserProfile(newProfile);
        return newProfile;
      }
    } catch (e) {
      debugPrint('Error creating/updating user profile from Firebase user: $e');
      return null;
    }
  }

  // Check if profile exists
  Future<bool> profileExists(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.exists;
    } catch (e) {
      debugPrint('Error checking if profile exists: $e');
      return false;
    }
  }
}





