import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/teacher_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final teacherSearchQueryProvider = StateProvider<String>((ref) => '');

final teacherListProvider =
    AsyncNotifierProvider<TeacherListNotifier, List<TeacherEntity>>(
      TeacherListNotifier.new,
    );

class TeacherListNotifier extends AsyncNotifier<List<TeacherEntity>> {
  @override
  Future<List<TeacherEntity>> build() => _fetch();

  Future<List<TeacherEntity>> _fetch() async {
    final repo = ref.read(teacherRepositoryProvider);
    final schoolId = ref.read(currentSchoolIdProvider);
    final query = ref.read(teacherSearchQueryProvider).trim();

    if (query.isNotEmpty) {
      return repo.searchTeachers(schoolId: schoolId, query: query);
    }
    return repo.getTeachers(schoolId: schoolId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> setSearchQuery(String query) async {
    ref.read(teacherSearchQueryProvider.notifier).state = query;
    await refresh();
  }

  /// Persists a new teacher via the repository and reloads the list.
  Future<void> addTeacher(TeacherEntity teacher) async {
    final repo = ref.read(teacherRepositoryProvider);
    await repo.createTeacher(teacher);
    await refresh();
  }

  /// Deletes a teacher via the repository and reloads the list.
  Future<void> deleteTeacher(String teacherId) async {
    final repo = ref.read(teacherRepositoryProvider);
    await repo.deleteTeacher(teacherId);
    await refresh();
  }

  /// Mirrors a login enable/disable (done via the `setUserDisabled` Cloud
  /// Function) into this teacher record's own `isActive` flag.
  Future<void> setActive(TeacherEntity teacher, bool isActive) async {
    final repo = ref.read(teacherRepositoryProvider);
    await repo.updateTeacher(teacher.copyWith(isActive: isActive));
    await refresh();
  }
}
