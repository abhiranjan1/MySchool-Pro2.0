import 'package:edu_connect/domain/entities/exam_result_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Published exam results for a single student (report card).
final studentExamResultsProvider =
    AsyncNotifierProvider.family<
      StudentExamResultsNotifier,
      List<ExamResultEntity>,
      String
    >(StudentExamResultsNotifier.new);

class StudentExamResultsNotifier
    extends FamilyAsyncNotifier<List<ExamResultEntity>, String> {
  @override
  Future<List<ExamResultEntity>> build(String arg) => _fetch(arg);

  Future<List<ExamResultEntity>> _fetch(String studentId) async {
    final repo = ref.read(examResultRepositoryProvider);
    final results = await repo.getResultsByStudent(studentId: studentId);
    results.sort((a, b) => a.subject.compareTo(b.subject));
    return results;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch(arg));
  }
}
