import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final studentSearchQueryProvider = StateProvider<String>((ref) => '');

final studentListProvider =
    AsyncNotifierProvider<StudentListNotifier, List<StudentEntity>>(
      StudentListNotifier.new,
    );

class StudentListNotifier extends AsyncNotifier<List<StudentEntity>> {
  @override
  Future<List<StudentEntity>> build() => _fetch();

  Future<List<StudentEntity>> _fetch() async {
    final repo = ref.read(studentRepositoryProvider);
    final schoolId = ref.read(currentSchoolIdProvider);
    final query = ref.read(studentSearchQueryProvider).trim();

    if (query.isNotEmpty) {
      return repo.searchStudents(schoolId: schoolId, query: query);
    }
    return repo.getStudents(schoolId: schoolId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> setSearchQuery(String query) async {
    ref.read(studentSearchQueryProvider.notifier).state = query;
    await refresh();
  }

  /// Creates a new student via the repository and reloads the list. Used by
  /// both the Admission flow and the Students screen's "add" shortcut.
  Future<void> addStudent(StudentEntity student) async {
    final repo = ref.read(studentRepositoryProvider);
    await repo.createStudent(student);
    await refresh();
  }

  /// Deletes a student via the repository and reloads the list.
  Future<void> deleteStudent(String studentId) async {
    final repo = ref.read(studentRepositoryProvider);
    await repo.deleteStudent(studentId);
    await refresh();
  }

  /// Updates a student via the repository and reloads the list (e.g. after
  /// linking a newly-added parent to [StudentEntity.parentIds]).
  Future<void> updateStudent(StudentEntity student) async {
    final repo = ref.read(studentRepositoryProvider);
    await repo.updateStudent(student);
    await refresh();
  }
}
