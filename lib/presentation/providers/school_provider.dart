import 'package:edu_connect/domain/entities/school_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// All schools on the platform — Super Admin panel only.
class SchoolsListNotifier extends StateNotifier<AsyncValue<List<SchoolEntity>>> {
  SchoolsListNotifier(this._ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  final Ref _ref;

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final schools = await _ref.read(schoolRepositoryProvider).getSchools();
      state = AsyncValue.data(schools);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> setActive(String schoolId, bool isActive) async {
    await _ref.read(schoolRepositoryProvider).setSchoolActive(
      schoolId: schoolId,
      isActive: isActive,
    );
    await refresh();
  }

  Future<SchoolEntity> createSchool(SchoolEntity school) async {
    final created = await _ref.read(schoolRepositoryProvider).createSchool(school);
    await refresh();
    return created;
  }

  Future<void> updateSchool(SchoolEntity school) async {
    await _ref.read(schoolRepositoryProvider).updateSchool(school);
    await refresh();
  }

  Future<void> deleteSchool(String schoolId) async {
    await _ref.read(schoolRepositoryProvider).deleteSchool(schoolId);
    await refresh();
  }

  Future<void> addPayment(String schoolId, SchoolPaymentRecord record) async {
    await _ref.read(schoolRepositoryProvider).addPaymentRecord(
      schoolId: schoolId,
      record: record,
    );
    await refresh();
  }
}

final schoolsListProvider =
    StateNotifierProvider<SchoolsListNotifier, AsyncValue<List<SchoolEntity>>>(
      (ref) => SchoolsListNotifier(ref),
    );

/// The signed-in user's own school (branding + access checks). `null` for a
/// Super Admin (belongs to no single school) or while signed out.
final currentSchoolProvider = FutureProvider<SchoolEntity?>((ref) async {
  final user = ref.watch(currentUserProvider);
  final schoolId = user?.schoolId;
  if (schoolId == null) return null;
  return ref.read(schoolRepositoryProvider).getSchoolById(schoolId);
});
