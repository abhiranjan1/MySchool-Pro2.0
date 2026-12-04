import 'package:edu_connect/domain/entities/exam_entity.dart';

/// Contract for exam schedule management.
abstract class ExamRepository {
  Future<List<ExamEntity>> getExams({
    required String schoolId,
    String? classId,
    ExamStatus? status,
  });

  Future<ExamEntity?> getExamById(String examId);

  Future<ExamEntity> createExam(ExamEntity exam);

  Future<ExamEntity> updateExam(ExamEntity exam);

  Future<void> deleteExam(String examId);
}
