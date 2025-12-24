import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    super.email,
    super.displayName,
    super.photoUrl,
    required super.provider,
    super.isPremium = false,
    super.premiumExpiryDate,
    super.deviceId,
  });

  /// Create UserModel from Firebase User
  factory UserModel.fromFirebaseUser(
    firebase_auth.User user,
    AuthProvider provider,
  ) {
    return UserModel(
      id: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
      provider: provider,
      isPremium: false, // Will be fetched from backend
      premiumExpiryDate: null, // Will be fetched from backend
    );
  }

  /// Create anonymous UserModel with device ID
  factory UserModel.anonymous(String deviceId) {
    return UserModel(
      id: deviceId,
      provider: AuthProvider.anonymous,
      deviceId: deviceId,
      isPremium: false,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'provider': provider.name,
      'isPremium': isPremium,
      'premiumExpiryDate': premiumExpiryDate?.toIso8601String(),
      'deviceId': deviceId,
    };
  }

  /// Create from JSON
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String?,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      provider: AuthProvider.values.firstWhere(
        (e) => e.name == json['provider'],
        orElse: () => AuthProvider.anonymous,
      ),
      isPremium: json['isPremium'] as bool? ?? false,
      premiumExpiryDate: json['premiumExpiryDate'] != null
          ? DateTime.parse(json['premiumExpiryDate'] as String)
          : null,
      deviceId: json['deviceId'] as String?,
    );
  }

  /// Copy with method
  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    AuthProvider? provider,
    bool? isPremium,
    DateTime? premiumExpiryDate,
    String? deviceId,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      provider: provider ?? this.provider,
      isPremium: isPremium ?? this.isPremium,
      premiumExpiryDate: premiumExpiryDate ?? this.premiumExpiryDate,
      deviceId: deviceId ?? this.deviceId,
    );
  }
}
