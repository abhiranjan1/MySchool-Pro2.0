import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/teacher_entity.dart';

class TeacherModel extends TeacherEntity {
  const TeacherModel({
    required super.id,
    required super.userId,
    required super.schoolId,
    required super.employeeId,
    required super.firstName,
    required super.lastName,
    required super.isActive,
    required super.joiningDate,
    super.subjects = const [],
    super.classIds = const [],
    super.sectionIds = const [],
    super.department,
    super.qualification,
    super.phone,
    super.email,
    super.photoUrl,
    super.metadata = const {},
  });

  factory TeacherModel.fromEntity(TeacherEntity entity) {
    return TeacherModel(
      id: entity.id,
      userId: entity.userId,
      schoolId: entity.schoolId,
      employeeId: entity.employeeId,
      firstName: entity.firstName,
      lastName: entity.lastName,
      subjects: entity.subjects,
      classIds: entity.classIds,
      sectionIds: entity.sectionIds,
      department: entity.department,
      qualification: entity.qualification,
      phone: entity.phone,
      email: entity.email,
      photoUrl: entity.photoUrl,
      isActive: entity.isActive,
      joiningDate: entity.joiningDate,
      metadata: entity.metadata,
    );
  }

  factory TeacherModel.fromJson(Map<String, dynamic> json) {
    return TeacherModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      employeeId: json['employeeId'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      subjects: ModelSerialization.parseStringList(json['subjects']),
      classIds: ModelSerialization.parseStringList(json['classIds']),
      sectionIds: ModelSerialization.parseStringList(json['sectionIds']),
      department: json['department'] as String?,
      qualification: json['qualification'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      photoUrl: json['photoUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      joiningDate:
          ModelSerialization.parseDateTime(json['joiningDate']) ??
          DateTime.now(),
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory TeacherModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return TeacherModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'schoolId': schoolId,
      'employeeId': employeeId,
      'firstName': firstName,
      'lastName': lastName,
      'subjects': subjects,
      'classIds': classIds,
      'sectionIds': sectionIds,
      'department': department,
      'qualification': qualification,
      'phone': phone,
      'email': email,
      'photoUrl': photoUrl,
      'isActive': isActive,
      'joiningDate': joiningDate.toIso8601String(),
      'metadata': metadata,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'schoolId': schoolId,
      'employeeId': employeeId,
      'firstName': firstName,
      'lastName': lastName,
      'subjects': subjects,
      'classIds': classIds,
      'sectionIds': sectionIds,
      'department': department,
      'qualification': qualification,
      'phone': phone,
      'email': email,
      'photoUrl': photoUrl,
      'isActive': isActive,
      'joiningDate': ModelSerialization.toFirestoreDateTime(joiningDate),
      'metadata': metadata,
    };
  }

  TeacherEntity toEntity() => this;
}
