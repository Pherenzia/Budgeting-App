import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:budgeting_app/services/auth_service.dart';
import 'package:budgeting_app/services/encryption_service.dart';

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
    _authService.authStateChanges.listen((User? user) async {
      if (user == null) {
        // User logged out - clear encryption keys
        await EncryptionService().clearKeys();
      }
      _user = user;
      _error = null;
      notifyListeners();
    });
  }
  
  // Initialize encryption (try local first, then password)
  Future<bool> initializeEncryption({String? password}) async {
    if (_user == null) return false;
    
    try {
      // Try to load from local storage first (faster)
      final encryptionService = EncryptionService();
      final loadedFromLocal = await encryptionService.initializeFromLocal();
      
      if (loadedFromLocal) {
        debugPrint('✅ Encryption initialized from local storage');
        return true;
      }
      
      // If not available locally and password provided, initialize with password
      if (password != null) {
        await encryptionService.initializeFromPassword(password, _user!.uid);
        debugPrint('✅ Encryption initialized with password');
        return true;
      }
      
      // For Google Sign-In, we'll need a different approach
      // For now, return false to indicate encryption needs password
      debugPrint('⚠️ Encryption requires password for initialization');
      return false;
    } catch (e) {
      debugPrint('❌ Error initializing encryption: $e');
      return false;
    }
  }

  // Sign in with Google
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _error = null;

    try {
      final userCredential = await _authService.signInWithGoogle();
      
      if (userCredential != null) {
        _user = userCredential.user;
        
        // For Google Sign-In, try to initialize from local storage
        // If that fails, user will be prompted for encryption password in HomeScreen
        await initializeEncryption();
        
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
        
        // Initialize encryption with password
        await initializeEncryption(password: password);
        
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
        
        // Initialize encryption with password (first time setup)
        await initializeEncryption(password: password);
        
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
      
      // Clear encryption keys on logout
      await EncryptionService().clearKeys();
      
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