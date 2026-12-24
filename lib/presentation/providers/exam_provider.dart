import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/exam_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final examListProvider =
    AsyncNotifierProvider<ExamListNotifier, List<ExamEntity>>(
      ExamListNotifier.new,
    );

class ExamListNotifier extends AsyncNotifier<List<ExamEntity>> {
  @override
  Future<List<ExamEntity>> build() => _fetch();

  Future<List<ExamEntity>> _fetch() async {
    final repo = ref.read(examRepositoryProvider);
    return repo.getExams(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> addExam(ExamEntity exam) async {
    final repo = ref.read(examRepositoryProvider);
    await repo.createExam(exam);
    await refresh();
  }

  Future<void> editExam(ExamEntity exam) async {
    final repo = ref.read(examRepositoryProvider);
    await repo.updateExam(exam);
    await refresh();
  }

  Future<void> removeExam(String examId) async {
    final repo = ref.read(examRepositoryProvider);
    await repo.deleteExam(examId);
    await refresh();
  }
}
