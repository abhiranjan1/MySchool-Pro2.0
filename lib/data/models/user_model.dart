import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_roles.dart';
import 'package:edu_connect/domain/entities/user_entity.dart';

/// Firestore / JSON serialization helpers shared across data models.
abstract final class ModelSerialization {
  static DateTime? parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  static dynamic toFirestoreDateTime(DateTime? value) {
    if (value == null) return null;
    return Timestamp.fromDate(value);
  }

  static Map<String, dynamic> parseMetadata(dynamic value) {
    if (value is Map<String, dynamic>) return Map<String, dynamic>.from(value);
    if (value is Map) {
      return value.map((key, val) => MapEntry(key.toString(), val));
    }
    return const {};
  }

  static List<String> parseStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return const [];
  }
}

/// Data transfer object for [UserEntity] with JSON and Firestore support.
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.displayName,
    required super.role,
    super.phone,
    super.photoUrl,
    super.schoolId,
    super.schoolName,
    super.isActive = true,
    super.createdAt,
    super.lastLoginAt,
    super.metadata = const {},
  });

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      email: entity.email,
      phone: entity.phone,
      displayName: entity.displayName,
      role: entity.role,
      schoolId: entity.schoolId,
      schoolName: entity.schoolName,
      photoUrl: entity.photoUrl,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      lastLoginAt: entity.lastLoginAt,
      metadata: entity.metadata,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      displayName: json['displayName'] as String? ?? 'User',
      role: UserRole.fromString(json['role'] as String?) ?? UserRole.student,
      schoolId: json['schoolId'] as String?,
      schoolName: json['schoolName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: ModelSerialization.parseDateTime(json['createdAt']),
      lastLoginAt: ModelSerialization.parseDateTime(json['lastLoginAt']),
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory UserModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return UserModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'displayName': displayName,
      'role': role.name,
      'schoolId': schoolId,
      'schoolName': schoolName,
      'photoUrl': photoUrl,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'metadata': metadata,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'phone': phone,
      'displayName': displayName,
      'role': role.name,
      'schoolId': schoolId,
      'schoolName': schoolName,
      'photoUrl': photoUrl,
      'isActive': isActive,
      'createdAt': ModelSerialization.toFirestoreDateTime(createdAt),
      'lastLoginAt': ModelSerialization.toFirestoreDateTime(lastLoginAt),
      'metadata': metadata,
    };
  }

  UserEntity toEntity() => this;

  @override
  UserModel copyWith({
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
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      schoolId: schoolId ?? this.schoolId,
      schoolName: schoolName ?? this.schoolName,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      metadata: metadata ?? this.metadata,
    );
  }
}
