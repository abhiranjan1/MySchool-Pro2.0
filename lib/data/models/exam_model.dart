import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/exam_entity.dart';

class ExamModel extends ExamEntity {
  const ExamModel({
    required super.id,
    required super.schoolId,
    required super.name,
    required super.type,
    required super.classId,
    required super.startDate,
    required super.endDate,
    required super.totalMarks,
    required super.passingMarks,
    required super.status,
    super.subjectId,
    super.academicYear,
    super.term,
    super.instructions,
    super.metadata = const {},
  });

  factory ExamModel.fromEntity(ExamEntity entity) {
    return ExamModel(
      id: entity.id,
      schoolId: entity.schoolId,
      name: entity.name,
      type: entity.type,
      classId: entity.classId,
      subjectId: entity.subjectId,
      startDate: entity.startDate,
      endDate: entity.endDate,
      totalMarks: entity.totalMarks,
      passingMarks: entity.passingMarks,
      status: entity.status,
      academicYear: entity.academicYear,
      term: entity.term,
      instructions: entity.instructions,
      metadata: entity.metadata,
    );
  }

  factory ExamModel.fromJson(Map<String, dynamic> json) {
    return ExamModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'unit',
      classId: json['classId'] as String? ?? '',
      subjectId: json['subjectId'] as String?,
      startDate:
          ModelSerialization.parseDateTime(json['startDate']) ?? DateTime.now(),
      endDate:
          ModelSerialization.parseDateTime(json['endDate']) ?? DateTime.now(),
      totalMarks: (json['totalMarks'] as num?)?.toDouble() ?? 100,
      passingMarks: (json['passingMarks'] as num?)?.toDouble() ?? 35,
      status:
          ExamStatus.fromString(json['status'] as String?) ??
          ExamStatus.scheduled,
      academicYear: json['academicYear'] as String?,
      term: json['term'] as String?,
      instructions: json['instructions'] as String?,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory ExamModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ExamModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'name': name,
      'type': type,
      'classId': classId,
      'subjectId': subjectId,
      'startDate': ModelSerialization.toFirestoreDateTime(startDate),
      'endDate': ModelSerialization.toFirestoreDateTime(endDate),
      'totalMarks': totalMarks,
      'passingMarks': passingMarks,
      'status': status.name,
      'academicYear': academicYear,
      'term': term,
      'instructions': instructions,
      'metadata': metadata,
    };
  }
}
