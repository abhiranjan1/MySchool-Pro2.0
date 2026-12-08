import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

T? _firstOrNull<T>(Iterable<T> items) {
  for (final item in items) {
    return item;
  }
  return null;
}

/// Resolves the [StudentEntity] linked to the signed-in user: the student
/// themselves when signed in as a student, or their first child when signed
/// in as a parent. Resolves to null for roles with no linked student record.
final myStudentProvider = FutureProvider<StudentEntity?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;

  final studentRepo = ref.read(studentRepositoryProvider);
  final students = await studentRepo.getStudents(schoolId: ref.read(currentSchoolIdProvider));

  final asStudent = _firstOrNull(students.where((s) => s.userId == user.id));
  if (asStudent != null) return asStudent;

  final parentRepo = ref.read(parentRepositoryProvider);
  final parents = await parentRepo.getParents(schoolId: ref.read(currentSchoolIdProvider));
  final parent = _firstOrNull(parents.where((p) => p.userId == user.id));
  if (parent == null || parent.childrenIds.isEmpty) return null;

  return _firstOrNull(students.where((s) => s.id == parent.childrenIds.first));
});
