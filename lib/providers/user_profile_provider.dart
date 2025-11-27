import 'package:flutter/foundation.dart';
import 'package:budgeting_app/models/user_profile.dart';
import 'package:budgeting_app/services/user_profile_service.dart';

class UserProfileProvider with ChangeNotifier {
  final UserProfileService _profileService = UserProfileService();
  
  UserProfile? _userProfile;
  bool _isLoading = false;
  String? _error;

  // Getters
  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasProfile => _userProfile != null;

  // Initialize and listen to profile changes
  void initialize(String uid) {
    _profileService.getUserProfileStream(uid).listen(
      (profile) {
        _userProfile = profile;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        debugPrint('Error listening to user profile: $error');
        notifyListeners();
      },
    );
  }

  // Load user profile once
  Future<void> loadUserProfile(String uid) async {
    _setLoading(true);
    _error = null;

    try {
      _userProfile = await _profileService.getUserProfile(uid);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load profile: ${e.toString()}';
      debugPrint('Error loading user profile: $e');
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  // Update display name
  Future<bool> updateDisplayName(String displayName) async {
    if (_userProfile == null) return false;
    
    _setLoading(true);
    _error = null;

    try {
      final success = await _profileService.updateDisplayName(
        _userProfile!.uid,
        displayName,
      );
      
      if (success) {
        _userProfile = _userProfile!.copyWith(
          displayName: displayName,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      } else {
        _error = 'Failed to update display name';
      }
      
      return success;
    } catch (e) {
      _error = 'Error updating display name: ${e.toString()}';
      debugPrint('Error updating display name: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update bio
  Future<bool> updateBio(String bio) async {
    if (_userProfile == null) return false;
    
    _setLoading(true);
    _error = null;

    try {
      final success = await _profileService.updateBio(_userProfile!.uid, bio);
      
      if (success) {
        _userProfile = _userProfile!.copyWith(
          bio: bio,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      } else {
        _error = 'Failed to update bio';
      }
      
      return success;
    } catch (e) {
      _error = 'Error updating bio: ${e.toString()}';
      debugPrint('Error updating bio: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update currency
  Future<bool> updateCurrency(String currency) async {
    if (_userProfile == null) return false;
    
    _setLoading(true);
    _error = null;

    try {
      final success = await _profileService.updateCurrency(
        _userProfile!.uid,
        currency,
      );
      
      if (success) {
        _userProfile = _userProfile!.copyWith(
          currency: currency,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      } else {
        _error = 'Failed to update currency';
      }
      
      return success;
    } catch (e) {
      _error = 'Error updating currency: ${e.toString()}';
      debugPrint('Error updating currency: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update monthly budget
  Future<bool> updateMonthlyBudget(double budget) async {
    if (_userProfile == null) return false;
    
    _setLoading(true);
    _error = null;

    try {
      final success = await _profileService.updateMonthlyBudget(
        _userProfile!.uid,
        budget,
      );
      
      if (success) {
        _userProfile = _userProfile!.copyWith(
          monthlyBudget: budget,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      } else {
        _error = 'Failed to update monthly budget';
      }
      
      return success;
    } catch (e) {
      _error = 'Error updating monthly budget: ${e.toString()}';
      debugPrint('Error updating monthly budget: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update hourly wage
  Future<bool> updateHourlyWage(double? hourlyWage) async {
    if (_userProfile == null) return false;

    _setLoading(true);
    _error = null;

    try {
      final success = await _profileService.updateHourlyWage(
        _userProfile!.uid,
        hourlyWage,
      );

      if (success) {
        _userProfile = _userProfile!.copyWith(
          hourlyWage: hourlyWage,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      } else {
        _error = 'Failed to update hourly wage';
      }

      return success;
    } catch (e) {
      _error = 'Error updating hourly wage: ${e.toString()}';
      debugPrint('Error updating hourly wage: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update date of birth
  Future<bool> updateDateOfBirth(DateTime dateOfBirth) async {
    if (_userProfile == null) return false;
    
    _setLoading(true);
    _error = null;

    try {
      final success = await _profileService.updateDateOfBirth(
        _userProfile!.uid,
        dateOfBirth,
      );
      
      if (success) {
        _userProfile = _userProfile!.copyWith(
          dateOfBirth: dateOfBirth,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      } else {
        _error = 'Failed to update date of birth';
      }
      
      return success;
    } catch (e) {
      _error = 'Error updating date of birth: ${e.toString()}';
      debugPrint('Error updating date of birth: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Update preferences
  Future<bool> updatePreferences(Map<String, dynamic> preferences) async {
    if (_userProfile == null) return false;
    
    _setLoading(true);
    _error = null;

    try {
      final success = await _profileService.updatePreferences(
        _userProfile!.uid,
        preferences,
      );
      
      if (success) {
        _userProfile = _userProfile!.copyWith(
          preferences: preferences,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      } else {
        _error = 'Failed to update preferences';
      }
      
      return success;
    } catch (e) {
      _error = 'Error updating preferences: ${e.toString()}';
      debugPrint('Error updating preferences: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Clear profile data
  void clearProfile() {
    _userProfile = null;
    _error = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}





