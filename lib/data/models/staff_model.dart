import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/staff_entity.dart';

class StaffModel extends StaffEntity {
  const StaffModel({
    required super.id,
    required super.schoolId,
    required super.name,
    required super.role,
    required super.department,
    required super.isActive,
    super.userId,
    super.phone,
    super.email,
    super.photoUrl,
    super.isOnLeave = false,
    super.metadata = const {},
  });

  factory StaffModel.fromEntity(StaffEntity entity) {
    return StaffModel(
      id: entity.id,
      schoolId: entity.schoolId,
      name: entity.name,
      role: entity.role,
      department: entity.department,
      userId: entity.userId,
      phone: entity.phone,
      email: entity.email,
      photoUrl: entity.photoUrl,
      isActive: entity.isActive,
      isOnLeave: entity.isOnLeave,
      metadata: entity.metadata,
    );
  }

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      role: json['role'] as String? ?? '',
      department: json['department'] as String? ?? '',
      userId: json['userId'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      photoUrl: json['photoUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      isOnLeave: json['isOnLeave'] as bool? ?? false,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory StaffModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return StaffModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'name': name,
      'role': role,
      'department': department,
      'userId': userId,
      'phone': phone,
      'email': email,
      'photoUrl': photoUrl,
      'isActive': isActive,
      'isOnLeave': isOnLeave,
      'metadata': metadata,
    };
  }
}
