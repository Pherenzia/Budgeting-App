import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:budgeting_app/services/user_profile_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  late final GoogleSignIn _googleSignIn;
  
  AuthService() {
    final clientId = dotenv.get('GOOGLE_CLIENT_ID');
    debugPrint('Google Client ID loaded: ${clientId.substring(0, clientId.indexOf('-'))}-***.apps.googleusercontent.com');
    _googleSignIn = GoogleSignIn(
      clientId: clientId,
      scopes: ['email', 'profile'],
    );
  }
  
  GoogleSignIn get googleSignIn => _googleSignIn;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final UserProfileService _userProfileService = UserProfileService();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Check if user is signed in
  bool get isSignedIn => _auth.currentUser != null;

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // On web, use signInSilently which works better with Google Identity Services
      if (kIsWeb) {
        debugPrint('Attempting Google Sign-In on web...');
        debugPrint('Client ID: ${dotenv.get('GOOGLE_CLIENT_ID')}');
        // Try silent sign-in first
        GoogleSignInAccount? googleUser = await _googleSignIn.signInSilently();
        
        // If silent sign-in fails, use regular sign-in
        if (googleUser == null) {
          googleUser = await _googleSignIn.signIn();
        }
        
        if (googleUser == null) {
          return null; // User cancelled the sign-in
        }

        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

        debugPrint('Web Google auth - accessToken: ${googleAuth.accessToken != null ? "present" : "null"}, idToken: ${googleAuth.idToken != null ? "present" : "null"}');

        // Create a new credential
        // Note: GoogleSignIn on web often doesn't provide idToken
        // We must have at least one token
        if (googleAuth.accessToken == null && googleAuth.idToken == null) {
          debugPrint('No tokens available from Google Sign-In');
          return null;
        }

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        debugPrint('Created GoogleAuthProvider credential');

        // Sign in to Firebase with the credential
        final UserCredential userCredential = await _auth.signInWithCredential(credential);
        
        debugPrint('Firebase sign-in successful');
        
        // Create or update user profile
        if (userCredential.user != null) {
          await _userProfileService.createOrUpdateFromFirebaseUser(userCredential.user!);
        }
        
        return userCredential;
      } else {
        // Use google_sign_in for mobile platforms
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
        
        if (googleUser == null) {
          return null; // User cancelled the sign-in
        }

        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

        // Create a new credential
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        // Sign in to Firebase with the credential
        final UserCredential userCredential = await _auth.signInWithCredential(credential);
        
        // Create or update user profile
        if (userCredential.user != null) {
          await _userProfileService.createOrUpdateFromFirebaseUser(userCredential.user!);
        }
        
        return userCredential;
      }
    } catch (e, stackTrace) {
      debugPrint('Error signing in with Google: $e');
      debugPrint('Stack trace: $stackTrace');
      // Check for specific error messages
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('invalid_client') || errorString.contains('401')) {
        debugPrint('❌ Invalid Client ID error. Please verify:');
        debugPrint('   1. GOOGLE_CLIENT_ID in .env matches Firebase Console');
        debugPrint('   2. Client ID in web/index.html matches .env');
        debugPrint('   3. Google Sign-In is enabled in Firebase Console');
        debugPrint('   4. Authorized domains include localhost in Firebase Console');
      }
      return null;
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Update last sign in
      if (userCredential.user != null) {
        await _userProfileService.updateLastSignIn(userCredential.user!.uid);
      }
      
      return userCredential;
    } catch (e) {
      debugPrint('Error signing in with email and password: $e');
      rethrow;
    }
  }

  // Register with email and password
  Future<UserCredential?> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Update display name if provided
      if (displayName != null && userCredential.user != null) {
        await userCredential.user!.updateDisplayName(displayName);
      }
      
      // Create user profile
      if (userCredential.user != null) {
        await _userProfileService.createOrUpdateFromFirebaseUser(userCredential.user!);
      }
      
      return userCredential;
    } catch (e) {
      debugPrint('Error registering with email and password: $e');
      rethrow;
    }
  }

  // Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } catch (e) {
      debugPrint('Error sending password reset email: $e');
      return false;
    }
  }

  // Send email verification
  Future<bool> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Error sending email verification: $e');
      return false;
    }
  }

  // Update email
  Future<bool> updateEmail(String newEmail) async {
    try {
      await _auth.currentUser?.updateEmail(newEmail);
      return true;
    } catch (e) {
      debugPrint('Error updating email: $e');
      return false;
    }
  }

  // Update password
  Future<bool> updatePassword(String newPassword) async {
    try {
      await _auth.currentUser?.updatePassword(newPassword);
      return true;
    } catch (e) {
      debugPrint('Error updating password: $e');
      return false;
    }
  }

  // Re-authenticate user (needed for sensitive operations)
  Future<bool> reauthenticateWithPassword(String password) async {
    try {
      final user = _auth.currentUser;
      if (user?.email == null) return false;
      
      final credential = EmailAuthProvider.credential(
        email: user!.email!,
        password: password,
      );
      
      await user.reauthenticateWithCredential(credential);
      return true;
    } catch (e) {
      debugPrint('Error re-authenticating: $e');
      return false;
    }
  }

  // Delete account
  Future<bool> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;
      
      // Delete user profile and data
      await _userProfileService.deleteUserProfile(user.uid);
      
      return true;
    } catch (e) {
      debugPrint('Error deleting account: $e');
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
  }
} 