import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budgeting_app/services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  User? _user;
  bool _isLoading = false;
  String? _error;

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  // Initialize auth state
  void initialize() {
    _authService.authStateChanges.listen((User? user) {
      _user = user;
      _error = null;
      notifyListeners();
    });
  }

  // Sign in with Google
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _error = null;

    try {
      final userCredential = await _authService.signInWithGoogle();
      
      if (userCredential != null) {
        _user = userCredential.user;
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _error = 'Sign in was cancelled';
        _setLoading(false);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Failed to sign in: ${e.toString()}';
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  // Sign in with email and password
  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final userCredential = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (userCredential != null) {
        _user = userCredential.user;
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _error = 'Sign in failed';
        _setLoading(false);
        notifyListeners();
        return false;
      }
    } on FirebaseAuthException catch (e) {
      _error = '[${e.code}] ${e.message}';
      _setLoading(false);
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to sign in: ${e.toString()}';
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  // Register with email and password
  Future<bool> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    _setLoading(true);
    _error = null;

    try {
      final userCredential = await _authService.registerWithEmailAndPassword(
        email: email,
        password: password,
        displayName: displayName,
      );
      
      if (userCredential != null) {
        _user = userCredential.user;
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _error = 'Registration failed';
        _setLoading(false);
        notifyListeners();
        return false;
      }
    } on FirebaseAuthException catch (e) {
      _error = '[${e.code}] ${e.message}';
      _setLoading(false);
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Failed to register: ${e.toString()}';
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  // Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _authService.sendPasswordResetEmail(email);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    _setLoading(true);
    
    try {
      await _authService.signOut();
      _user = null;
      _error = null;
    } catch (e) {
      _error = 'Failed to sign out: ${e.toString()}';
    } finally {
      _setLoading(false);
      notifyListeners();
    }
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