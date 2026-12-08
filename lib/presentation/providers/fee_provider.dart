import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/fee_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final feeStatusFilterProvider = StateProvider<FeeStatus?>((ref) => null);

final feeListProvider = AsyncNotifierProvider<FeeListNotifier, List<FeeEntity>>(
  FeeListNotifier.new,
);

class FeeListNotifier extends AsyncNotifier<List<FeeEntity>> {
  @override
  Future<List<FeeEntity>> build() => _fetch();

  Future<List<FeeEntity>> _fetch() async {
    final feeRepo = ref.read(feeRepositoryProvider);
    final studentRepo = ref.read(studentRepositoryProvider);
    final statusFilter = ref.read(feeStatusFilterProvider);

    final students = await studentRepo.getStudents(schoolId: ref.read(currentSchoolIdProvider));
    final allFees = <FeeEntity>[];

    for (final student in students) {
      final fees = await feeRepo.getFeesByStudent(
        studentId: student.id,
        schoolId: ref.read(currentSchoolIdProvider),
        status: statusFilter,
      );
      allFees.addAll(fees);
    }

    allFees.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return allFees;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> setStatusFilter(FeeStatus? status) async {
    ref.read(feeStatusFilterProvider.notifier).state = status;
    await refresh();
  }
}

/// Fee records for a single student (used by student/parent fee screens).
final studentFeesProvider =
    AsyncNotifierProvider.family<StudentFeesNotifier, List<FeeEntity>, String>(
      StudentFeesNotifier.new,
    );

class StudentFeesNotifier extends FamilyAsyncNotifier<List<FeeEntity>, String> {
  @override
  Future<List<FeeEntity>> build(String arg) => _fetch(arg);

  Future<List<FeeEntity>> _fetch(String studentId) async {
    final feeRepo = ref.read(feeRepositoryProvider);
    final studentRepo = ref.read(studentRepositoryProvider);

    // getFeesByStudent needs the student's schoolId as well as their id
    // (see the comment on FeeRepository.getFeesByStudent): a single-doc
    // get() by id is always allowed, so this extra lookup doesn't hit the
    // same list-query rule restriction the fees query itself is subject
    // to.
    final student = await studentRepo.getStudentById(studentId);
    if (student == null) return const [];

    final fees = await feeRepo.getFeesByStudent(
      studentId: studentId,
      schoolId: student.schoolId,
    );
    fees.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return fees;
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch(arg));
  }
}
