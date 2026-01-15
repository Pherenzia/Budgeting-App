import 'dart:convert';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:crypto/crypto.dart';
import 'package:pointycastle/export.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Service for client-side encryption using AES-256-GCM
/// Implements master key pattern: master key stored encrypted in Firestore
class EncryptionService {
  static const String _localMasterKeyKey = 'local_master_key_encrypted';
  static const String _keyInitializedKey = 'encryption_initialized';
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Master encryption key (used for data encryption/decryption)
  encrypt.Key? _masterKey;
  
  // Password-derived key (used to encrypt/decrypt master key)
  encrypt.Key? _passwordKey;
  
  // Singleton pattern
  static final EncryptionService _instance = EncryptionService._internal();
  factory EncryptionService() => _instance;
  EncryptionService._internal();
  
  // Check if encryption is initialized
  bool get isInitialized => _masterKey != null;
  
  // Get current user ID
  String? get userId => _auth.currentUser?.uid;
  
  /// Initialize encryption with user password
  /// This should be called after user login
  Future<void> initializeFromPassword(String password, String userId) async {
    try {
      // Derive password key from password + userId
      _passwordKey = _deriveKeyFromPassword(password, userId);
      
      // Try to get master key from Firestore
      final encryptedMasterKey = await _getMasterKeyFromFirestore(userId);
      
      if (encryptedMasterKey != null) {
        // Master key exists: decrypt it
        _masterKey = _decryptMasterKey(encryptedMasterKey);
        debugPrint('✅ Master key retrieved and decrypted from Firestore');
      } else {
        // First time: generate new master key
        _masterKey = encrypt.Key.fromSecureRandom(32); // 256-bit key
        await _storeMasterKeyInFirestore(userId);
        debugPrint('✅ New master key generated and stored in Firestore');
      }
      
      // Store master key locally (encrypted with device-specific key) for faster access
      await _storeMasterKeyLocally();
      
    } catch (e, stackTrace) {
      debugPrint('❌ Error initializing encryption: $e');
      debugPrint('Stack trace: $stackTrace');
      rethrow;
    }
  }
  
  /// Initialize from locally stored master key (if available)
  /// This allows faster access without password on same device
  Future<bool> initializeFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encryptedLocalKey = prefs.getString(_localMasterKeyKey);
      
      if (encryptedLocalKey == null) {
        return false; // No local key available
      }
      
      // Decrypt local key using device-specific key
      // For now, we'll use a simple approach - in production, use device-specific encryption
      // This is a simplified version - you may want to use device-specific keys
      final deviceKey = _getDeviceKey();
      final localKey = _decryptWithKey(encryptedLocalKey, deviceKey);
      
      if (localKey != null) {
        _masterKey = encrypt.Key.fromBase64(localKey);
        debugPrint('✅ Master key loaded from local storage');
        return true;
      }
      
      return false;
    } catch (e) {
      debugPrint('Error loading local master key: $e');
      return false;
    }
  }
  
  /// Derive encryption key from password using PBKDF2
  encrypt.Key _deriveKeyFromPassword(String password, String salt) {
    // Use PBKDF2 with SHA-256
    final pbkdf2 = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(Pbkdf2Parameters(
        utf8.encode(salt),
        100000, // Iteration count (high for security)
        32, // Key length in bytes (256 bits)
      ));
    
    final keyBytes = pbkdf2.process(utf8.encode(password));
    return encrypt.Key(Uint8List.fromList(keyBytes));
  }
  
  /// Get device-specific key for local storage encryption
  encrypt.Key _getDeviceKey() {
    // In a real implementation, you'd use device-specific identifiers
    // For now, we'll use a combination of user ID and a constant
    // This is less secure but functional - consider using device ID or biometrics
    final deviceId = userId ?? 'default_device';
    final keyBytes = sha256.convert(utf8.encode('device_key_$deviceId')).bytes;
    return encrypt.Key(Uint8List.fromList(keyBytes));
  }
  
  /// Get master key from Firestore
  Future<String?> _getMasterKeyFromFirestore(String userId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('keys')
          .doc('master')
          .get();
      
      if (doc.exists && doc.data() != null) {
        return doc.data()!['encryptedKey'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint('Error getting master key from Firestore: $e');
      return null;
    }
  }
  
  /// Store master key encrypted in Firestore
  Future<void> _storeMasterKeyInFirestore(String userId) async {
    if (_masterKey == null || _passwordKey == null) {
      throw Exception('Master key or password key not available');
    }
    
    try {
      // Encrypt master key with password-derived key
      final encryptedMasterKey = _encryptWithKey(_masterKey!.base64, _passwordKey!);
      
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('keys')
          .doc('master')
          .set({
        'encryptedKey': encryptedMasterKey,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      debugPrint('✅ Master key stored in Firestore');
    } catch (e) {
      debugPrint('Error storing master key in Firestore: $e');
      rethrow;
    }
  }
  
  /// Encrypt master key with password key
  String _encryptWithKey(String plaintext, encrypt.Key key) {
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.gcm));
    final encrypted = encrypter.encrypt(plaintext, iv: iv);
    
    // Format: base64(iv):base64(encrypted)
    return '${iv.base64}:${encrypted.base64}';
  }
  
  /// Decrypt master key with password key
  encrypt.Key _decryptMasterKey(String encryptedData) {
    if (_passwordKey == null) {
      throw Exception('Password key not available');
    }
    
    final decrypted = _decryptWithKey(encryptedData, _passwordKey!);
    if (decrypted == null) {
      throw Exception('Failed to decrypt master key');
    }
    
    return encrypt.Key.fromBase64(decrypted);
  }
  
  /// Decrypt with a key
  String? _decryptWithKey(String encryptedData, encrypt.Key key) {
    try {
      final parts = encryptedData.split(':');
      if (parts.length != 2) {
        return null;
      }
      
      final iv = encrypt.IV.fromBase64(parts[0]);
      final encrypted = encrypt.Encrypted.fromBase64(parts[1]);
      
      final encrypter = encrypt.Encrypter(encrypt.AES(key, mode: encrypt.AESMode.gcm));
      return encrypter.decrypt(encrypted, iv: iv);
    } catch (e) {
      debugPrint('Error decrypting with key: $e');
      return null;
    }
  }
  
  /// Store master key locally (encrypted)
  Future<void> _storeMasterKeyLocally() async {
    if (_masterKey == null) return;
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final deviceKey = _getDeviceKey();
      final encrypted = _encryptWithKey(_masterKey!.base64, deviceKey);
      
      await prefs.setString(_localMasterKeyKey, encrypted);
      await prefs.setBool(_keyInitializedKey, true);
    } catch (e) {
      debugPrint('Error storing master key locally: $e');
    }
  }
  
  /// Generate IV for encryption
  encrypt.IV _generateIV() {
    return encrypt.IV.fromSecureRandom(16); // 128-bit IV for AES
  }
  
  /// Encrypt a string value
  String encryptString(String plaintext) {
    if (_masterKey == null) {
      throw Exception('Encryption not initialized. Call initializeFromPassword() first.');
    }
    
    if (plaintext.isEmpty) {
      return plaintext; // Don't encrypt empty strings
    }
    
    try {
      final iv = _generateIV();
      final encrypter = encrypt.Encrypter(encrypt.AES(_masterKey!, mode: encrypt.AESMode.gcm));
      final encrypted = encrypter.encrypt(plaintext, iv: iv);
      
      // Format: base64(iv):base64(encrypted)
      return '${iv.base64}:${encrypted.base64}';
    } catch (e) {
      debugPrint('Error encrypting string: $e');
      rethrow;
    }
  }
  
  /// Decrypt a string value
  String decryptString(String ciphertext) {
    if (_masterKey == null) {
      throw Exception('Encryption not initialized. Call initializeFromPassword() first.');
    }
    
    if (ciphertext.isEmpty) {
      return ciphertext; // Empty strings are not encrypted
    }
    
    // Check if data is encrypted (has the format iv:encrypted)
    if (!ciphertext.contains(':')) {
      // Not encrypted, return as-is (for backward compatibility)
      return ciphertext;
    }
    
    try {
      final parts = ciphertext.split(':');
      if (parts.length != 2) {
        throw Exception('Invalid encrypted data format');
      }
      
      final iv = encrypt.IV.fromBase64(parts[0]);
      final encrypted = encrypt.Encrypted.fromBase64(parts[1]);
      
      final encrypter = encrypt.Encrypter(encrypt.AES(_masterKey!, mode: encrypt.AESMode.gcm));
      return encrypter.decrypt(encrypted, iv: iv);
    } catch (e) {
      debugPrint('Error decrypting string: $e');
      // Return original if decryption fails (might be unencrypted data)
      return ciphertext;
    }
  }
  
  /// Encrypt a number (convert to string, encrypt)
  String encryptNumber(double number) {
    return encryptString(number.toString());
  }
  
  /// Decrypt a number
  double decryptNumber(String encryptedNumber) {
    final decrypted = decryptString(encryptedNumber);
    return double.parse(decrypted);
  }
  
  /// Encrypt specific fields in a Map
  Map<String, dynamic> encryptMap(
    Map<String, dynamic> data,
    List<String> fieldsToEncrypt,
  ) {
    if (!isInitialized) {
      debugPrint('Warning: Encryption not initialized, returning unencrypted data');
      return data;
    }
    
    final encrypted = Map<String, dynamic>.from(data);
    
    for (var field in fieldsToEncrypt) {
      if (encrypted.containsKey(field) && encrypted[field] != null) {
        try {
          if (encrypted[field] is String) {
            encrypted[field] = encryptString(encrypted[field] as String);
          } else if (encrypted[field] is num) {
            encrypted[field] = encryptNumber((encrypted[field] as num).toDouble());
          }
        } catch (e) {
          debugPrint('Error encrypting field $field: $e');
          // Keep original value if encryption fails
        }
      }
    }
    
    // Mark as encrypted
    encrypted['_encrypted'] = true;
    encrypted['_encryptedFields'] = fieldsToEncrypt;
    
    return encrypted;
  }
  
  /// Decrypt specific fields in a Map
  Map<String, dynamic> decryptMap(Map<String, dynamic> data) {
    // Check if data is encrypted
    if (data['_encrypted'] != true) {
      return data; // Not encrypted, return as-is
    }
    
    if (!isInitialized) {
      debugPrint('Warning: Encryption not initialized, cannot decrypt data');
      return data; // Return encrypted data if we can't decrypt
    }
    
    final decrypted = Map<String, dynamic>.from(data);
    final encryptedFields = (data['_encryptedFields'] as List<dynamic>?)
        ?.map((e) => e.toString())
        .toList() ?? [];
    
    for (var field in encryptedFields) {
      if (decrypted.containsKey(field) && decrypted[field] != null) {
        try {
          final encryptedValue = decrypted[field] as String;
          
          // Try to decrypt as number first, then string
          try {
            decrypted[field] = decryptNumber(encryptedValue);
          } catch (_) {
            decrypted[field] = decryptString(encryptedValue);
          }
        } catch (e) {
          debugPrint('Error decrypting field $field: $e');
          // Keep encrypted value if decryption fails
        }
      }
    }
    
    // Remove encryption metadata
    decrypted.remove('_encrypted');
    decrypted.remove('_encryptedFields');
    
    return decrypted;
  }
  
  /// Update master key encryption when password changes
  Future<void> updatePasswordKey(String newPassword, String userId) async {
    if (_masterKey == null) {
      throw Exception('Master key not available');
    }
    
    try {
      // Derive new password key
      final newPasswordKey = _deriveKeyFromPassword(newPassword, userId);
      
      // Re-encrypt master key with new password key
      _passwordKey = newPasswordKey;
      await _storeMasterKeyInFirestore(userId);
      
      debugPrint('✅ Master key re-encrypted with new password');
    } catch (e) {
      debugPrint('Error updating password key: $e');
      rethrow;
    }
  }
  
  /// Clear all encryption keys (on logout)
  Future<void> clearKeys() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_localMasterKeyKey);
      await prefs.remove(_keyInitializedKey);
      
      _masterKey = null;
      _passwordKey = null;
      
      debugPrint('✅ Encryption keys cleared');
    } catch (e) {
      debugPrint('Error clearing keys: $e');
    }
  }
  
  /// Check if encryption is enabled for user
  Future<bool> isEncryptionEnabled(String userId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('keys')
          .doc('master')
          .get();
      
      return doc.exists;
    } catch (e) {
      return false;
    }
  }
}

