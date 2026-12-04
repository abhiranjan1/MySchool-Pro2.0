import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/timetable_entry_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final timetableClassIdProvider = StateProvider<String>(
  (ref) => MockData.class10Id,
);
final timetableSectionIdProvider = StateProvider<String>(
  (ref) => MockData.sectionAId,
);

final timetableEntriesProvider =
    AsyncNotifierProvider<TimetableEntriesNotifier, List<TimetableEntryEntity>>(
      TimetableEntriesNotifier.new,
    );

class TimetableEntriesNotifier
    extends AsyncNotifier<List<TimetableEntryEntity>> {
  @override
  Future<List<TimetableEntryEntity>> build() => _fetch();

  Future<List<TimetableEntryEntity>> _fetch() async {
    final repo = ref.read(timetableRepositoryProvider);
    return repo.getEntries(
      schoolId: MockData.schoolId,
      classId: ref.read(timetableClassIdProvider),
      sectionId: ref.read(timetableSectionIdProvider),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> setClass(String classId) async {
    ref.read(timetableClassIdProvider.notifier).state = classId;
    await refresh();
  }
}

/// Read-only weekly timetable for a specific class/section, keyed by
/// (classId, sectionId) so the student/parent view never collides with the
/// mutable admin-editor state above.
final classTimetableProvider =
    FutureProvider.family<
      List<TimetableEntryEntity>,
      (String classId, String sectionId)
    >((ref, args) {
      final repo = ref.read(timetableRepositoryProvider);
      return repo.getEntries(
        schoolId: MockData.schoolId,
        classId: args.$1,
        sectionId: args.$2,
      );
    });
