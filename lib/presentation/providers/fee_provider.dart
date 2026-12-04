import 'package:edu_connect/data/mock/mock_data.dart';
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

    final students =
        await studentRepo.getStudents(schoolId: MockData.schoolId);
    final allFees = <FeeEntity>[];

    for (final student in students) {
      final fees = await feeRepo.getFeesByStudent(
        studentId: student.id,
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
