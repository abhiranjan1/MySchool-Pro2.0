import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/staff_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final staffListProvider =
    AsyncNotifierProvider<StaffListNotifier, List<StaffEntity>>(
      StaffListNotifier.new,
    );

class StaffListNotifier extends AsyncNotifier<List<StaffEntity>> {
  @override
  Future<List<StaffEntity>> build() => _fetch();

  Future<List<StaffEntity>> _fetch() async {
    final repo = ref.read(staffRepositoryProvider);
    return repo.getStaff(schoolId: ref.read(currentSchoolIdProvider));
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> addStaff(StaffEntity staff) async {
    final repo = ref.read(staffRepositoryProvider);
    await repo.createStaff(staff);
    await refresh();
  }

  Future<void> deleteStaff(String staffId) async {
    final repo = ref.read(staffRepositoryProvider);
    await repo.deleteStaff(staffId);
    await refresh();
  }

  /// Mirrors a login enable/disable (done via the `setUserDisabled` Cloud
  /// Function) into this staff record's own `isActive` flag, so the list
  /// screen's status chip reflects it without a second fetch.
  Future<void> setActive(StaffEntity staff, bool isActive) async {
    final repo = ref.read(staffRepositoryProvider);
    await repo.updateStaff(staff.copyWith(isActive: isActive));
    await refresh();
  }
}
