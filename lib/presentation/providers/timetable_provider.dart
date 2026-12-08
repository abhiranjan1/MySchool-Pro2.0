import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/timetable_entry_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// These used to default to a single hardcoded 'Class 10 / Section A' (the
// only class that ever existed in the demo data), so the admin timetable
// editor could never actually show or edit any other class. There's no
// single sensible default now that classes/sections are school-defined
// master data (see ClassSectionSetupScreen) — the screen sets a real value
// as soon as it loads the school's own class list, these just need to start
// as *something* non-null in the meantime.
final timetableClassIdProvider = StateProvider<String>((ref) => '');
final timetableSectionIdProvider = StateProvider<String>((ref) => '');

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
      schoolId: ref.read(currentSchoolIdProvider),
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

  Future<void> setClassAndSection(String classId, String sectionId) async {
    ref.read(timetableClassIdProvider.notifier).state = classId;
    ref.read(timetableSectionIdProvider.notifier).state = sectionId;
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
        schoolId: ref.read(currentSchoolIdProvider),
        classId: args.$1,
        sectionId: args.$2,
      );
    });
