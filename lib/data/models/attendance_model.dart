import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/attendance_entity.dart';

class AttendanceModel extends AttendanceEntity {
  const AttendanceModel({
    required super.id,
    required super.studentId,
    required super.classId,
    required super.sectionId,
    required super.schoolId,
    required super.date,
    required super.status,
    required super.markedAt,
    super.markedBy,
    super.remarks,
    super.metadata = const {},
  });

  factory AttendanceModel.fromEntity(AttendanceEntity entity) {
    return AttendanceModel(
      id: entity.id,
      studentId: entity.studentId,
      classId: entity.classId,
      sectionId: entity.sectionId,
      schoolId: entity.schoolId,
      date: entity.date,
      status: entity.status,
      markedBy: entity.markedBy,
      markedAt: entity.markedAt,
      remarks: entity.remarks,
      metadata: entity.metadata,
    );
  }

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      classId: json['classId'] as String? ?? '',
      sectionId: json['sectionId'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      date: ModelSerialization.parseDateTime(json['date']) ?? DateTime.now(),
      status:
          AttendanceStatus.fromString(json['status'] as String?) ??
          AttendanceStatus.present,
      markedBy: json['markedBy'] as String?,
      markedAt:
          ModelSerialization.parseDateTime(json['markedAt']) ?? DateTime.now(),
      remarks: json['remarks'] as String?,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory AttendanceModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return AttendanceModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'classId': classId,
      'sectionId': sectionId,
      'schoolId': schoolId,
      'date': date.toIso8601String(),
      'status': status.name,
      'markedBy': markedBy,
      'markedAt': markedAt.toIso8601String(),
      'remarks': remarks,
      'metadata': metadata,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'studentId': studentId,
      'classId': classId,
      'sectionId': sectionId,
      'schoolId': schoolId,
      'date': ModelSerialization.toFirestoreDateTime(date),
      'status': status.name,
      'markedBy': markedBy,
      'markedAt': ModelSerialization.toFirestoreDateTime(markedAt),
      'remarks': remarks,
      'metadata': metadata,
    };
  }

  AttendanceEntity toEntity() => this;
}
