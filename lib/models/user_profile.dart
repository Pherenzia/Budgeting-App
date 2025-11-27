import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String? email;
  final String? displayName;
  final String? photoURL;
  final DateTime? dateOfBirth;
  final String? bio;
  final String? currency;
  final double? monthlyBudget;
  final double? hourlyWage;
  final Map<String, dynamic>? preferences;
  final DateTime createdAt;
  final DateTime? lastSignIn;
  final DateTime? updatedAt;

  UserProfile({
    required this.uid,
    this.email,
    this.displayName,
    this.photoURL,
    this.dateOfBirth,
    this.bio,
    this.currency = 'USD',
    this.monthlyBudget,
    this.hourlyWage,
    this.preferences,
    required this.createdAt,
    this.lastSignIn,
    this.updatedAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'bio': bio,
      'currency': currency,
      'monthlyBudget': monthlyBudget,
      'hourlyWage': hourlyWage,
      'preferences': preferences ?? {},
      'createdAt': Timestamp.fromDate(createdAt),
      'lastSignIn': lastSignIn != null ? Timestamp.fromDate(lastSignIn!) : null,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : FieldValue.serverTimestamp(),
    };
  }

  // Create from Firestore document
  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      email: map['email'],
      displayName: map['displayName'],
      photoURL: map['photoURL'],
      dateOfBirth: map['dateOfBirth'] != null 
          ? DateTime.parse(map['dateOfBirth']) 
          : null,
      bio: map['bio'],
      currency: map['currency'] ?? 'USD',
      monthlyBudget: map['monthlyBudget']?.toDouble(),
      hourlyWage: map['hourlyWage'] != null ? (map['hourlyWage'] as num).toDouble() : null,
      preferences: map['preferences'] != null 
          ? Map<String, dynamic>.from(map['preferences']) 
          : null,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastSignIn: (map['lastSignIn'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  // Copy with method for updates
  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoURL,
    DateTime? dateOfBirth,
    String? bio,
    String? currency,
    double? monthlyBudget,
    double? hourlyWage,
    Map<String, dynamic>? preferences,
    DateTime? createdAt,
    DateTime? lastSignIn,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      bio: bio ?? this.bio,
      currency: currency ?? this.currency,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      hourlyWage: hourlyWage ?? this.hourlyWage,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt ?? this.createdAt,
      lastSignIn: lastSignIn ?? this.lastSignIn,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Get initials for avatar
  String getInitials() {
    if (displayName == null || displayName!.isEmpty) {
      return email != null && email!.isNotEmpty 
          ? email!.substring(0, 1).toUpperCase()
          : '?';
    }
    
    final parts = displayName!.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return displayName![0].toUpperCase();
  }

  // Get display name or email
  String getDisplayNameOrEmail() {
    return displayName ?? email ?? 'Anonymous User';
  }
}





