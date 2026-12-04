import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/exam_result_entity.dart';

class ExamResultModel extends ExamResultEntity {
  const ExamResultModel({
    required super.id,
    required super.examId,
    required super.studentId,
    required super.schoolId,
    required super.subject,
    required super.marksObtained,
    required super.totalMarks,
    super.grade,
    super.remarks,
    super.publishedAt,
  });

  factory ExamResultModel.fromEntity(ExamResultEntity entity) {
    return ExamResultModel(
      id: entity.id,
      examId: entity.examId,
      studentId: entity.studentId,
      schoolId: entity.schoolId,
      subject: entity.subject,
      marksObtained: entity.marksObtained,
      totalMarks: entity.totalMarks,
      grade: entity.grade,
      remarks: entity.remarks,
      publishedAt: entity.publishedAt,
    );
  }

  factory ExamResultModel.fromJson(Map<String, dynamic> json) {
    return ExamResultModel(
      id: json['id'] as String? ?? '',
      examId: json['examId'] as String? ?? '',
      studentId: json['studentId'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      marksObtained: (json['marksObtained'] as num?)?.toDouble() ?? 0,
      totalMarks: (json['totalMarks'] as num?)?.toDouble() ?? 100,
      grade: json['grade'] as String?,
      remarks: json['remarks'] as String?,
      publishedAt: ModelSerialization.parseDateTime(json['publishedAt']),
    );
  }

  factory ExamResultModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return ExamResultModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'examId': examId,
      'studentId': studentId,
      'schoolId': schoolId,
      'subject': subject,
      'marksObtained': marksObtained,
      'totalMarks': totalMarks,
      'grade': grade,
      'remarks': remarks,
      'publishedAt': publishedAt == null
          ? null
          : ModelSerialization.toFirestoreDateTime(publishedAt!),
    };
  }
}
