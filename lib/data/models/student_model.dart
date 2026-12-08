import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';

class StudentModel extends StudentEntity {
  const StudentModel({
    required super.id,
    required super.userId,
    required super.schoolId,
    required super.admissionNumber,
    required super.firstName,
    required super.lastName,
    required super.classId,
    required super.sectionId,
    required super.isActive,
    required super.createdAt,
    super.rollNumber,
    super.dateOfBirth,
    super.gender,
    super.bloodGroup,
    super.address,
    super.phone,
    super.parentIds = const [],
    super.photoUrl,
    super.metadata = const {},
  });

  factory StudentModel.fromEntity(StudentEntity entity) {
    return StudentModel(
      id: entity.id,
      userId: entity.userId,
      schoolId: entity.schoolId,
      admissionNumber: entity.admissionNumber,
      firstName: entity.firstName,
      lastName: entity.lastName,
      classId: entity.classId,
      sectionId: entity.sectionId,
      rollNumber: entity.rollNumber,
      dateOfBirth: entity.dateOfBirth,
      gender: entity.gender,
      bloodGroup: entity.bloodGroup,
      address: entity.address,
      phone: entity.phone,
      parentIds: entity.parentIds,
      photoUrl: entity.photoUrl,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      metadata: entity.metadata,
    );
  }

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      admissionNumber: json['admissionNumber'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      classId: json['classId'] as String? ?? '',
      sectionId: json['sectionId'] as String? ?? '',
      rollNumber: json['rollNumber'] as String?,
      dateOfBirth: ModelSerialization.parseDateTime(json['dateOfBirth']),
      gender: json['gender'] as String?,
      bloodGroup: json['bloodGroup'] as String?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      parentIds: ModelSerialization.parseStringList(json['parentIds']),
      photoUrl: json['photoUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt:
          ModelSerialization.parseDateTime(json['createdAt']) ?? DateTime.now(),
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory StudentModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return StudentModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'schoolId': schoolId,
      'admissionNumber': admissionNumber,
      'firstName': firstName,
      'lastName': lastName,
      'classId': classId,
      'sectionId': sectionId,
      'rollNumber': rollNumber,
      'dateOfBirth': dateOfBirth?.toIso8601String(),
      'gender': gender,
      'bloodGroup': bloodGroup,
      'address': address,
      'phone': phone,
      'parentIds': parentIds,
      'photoUrl': photoUrl,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'metadata': metadata,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'schoolId': schoolId,
      'admissionNumber': admissionNumber,
      'firstName': firstName,
      'lastName': lastName,
      'classId': classId,
      'sectionId': sectionId,
      'rollNumber': rollNumber,
      'dateOfBirth': ModelSerialization.toFirestoreDateTime(dateOfBirth),
      'gender': gender,
      'bloodGroup': bloodGroup,
      'address': address,
      'phone': phone,
      'parentIds': parentIds,
      'photoUrl': photoUrl,
      'isActive': isActive,
      'createdAt': ModelSerialization.toFirestoreDateTime(createdAt),
      'metadata': metadata,
    };
  }

  StudentEntity toEntity() => this;
}
