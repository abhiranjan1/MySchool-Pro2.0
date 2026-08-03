import 'package:edu_connect/core/constants/app_roles.dart';

/// Authenticated user shared across domain, data, and presentation layers.
class UserEntity {
  const UserEntity({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    this.phone,
    this.photoUrl,
    this.schoolId,
    this.schoolName,
    this.isActive = true,
    this.createdAt,
    this.lastLoginAt,
    this.metadata = const {},
  });

  final String id;
  final String email;
  final String displayName;
  final UserRole role;
  final String? phone;
  final String? photoUrl;
  final String? schoolId;
  final String? schoolName;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;
  final Map<String, dynamic> metadata;

  /// Alias used by some UI widgets.
  String? get avatarUrl => photoUrl;

  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserEntity copyWith({
    String? id,
    String? email,
    String? displayName,
    UserRole? role,
    String? phone,
    String? photoUrl,
    String? schoolId,
    String? schoolName,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    Map<String, dynamic>? metadata,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      photoUrl: photoUrl ?? this.photoUrl,
      schoolId: schoolId ?? this.schoolId,
      schoolName: schoolName ?? this.schoolName,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      metadata: metadata ?? this.metadata,
    );
  }
}
