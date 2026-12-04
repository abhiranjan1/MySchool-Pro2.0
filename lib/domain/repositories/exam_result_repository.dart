import 'package:edu_connect/domain/entities/exam_result_entity.dart';

/// Contract for per-student, per-subject exam marks and report cards.
abstract class ExamResultRepository {
  Future<List<ExamResultEntity>> getResultsByStudent({
    required String studentId,
    String? examId,
  });

  Future<List<ExamResultEntity>> getResultsByExam(String examId);

  Future<ExamResultEntity> upsertResult(ExamResultEntity result);

  Future<void> deleteResult(String resultId);
}
