import 'package:edu_connect/presentation/providers/class_section_defaults.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final homeworkStatusFilterProvider = StateProvider<HomeworkStatus?>(
  (ref) => null,
);

// Used to default to a single hardcoded 'Class 10 / Section A' (the only
// class that ever existed in the demo data), so every role saw/assigned
// homework for that one class regardless of who was actually signed in.
// Classes/sections are now school-defined master data — the teacher/admin
// screens set this from a picker, and student/parent screens set it from
// the signed-in student's own class via myStudentProvider.
final homeworkClassIdProvider = StateProvider<String>((ref) => '');
final homeworkSectionIdProvider = StateProvider<String>((ref) => '');

final homeworkListProvider =
    AsyncNotifierProvider<HomeworkListNotifier, List<HomeworkEntity>>(
      HomeworkListNotifier.new,
    );

class HomeworkListNotifier extends AsyncNotifier<List<HomeworkEntity>> {
  @override
  Future<List<HomeworkEntity>> build() => _fetch();

  Future<List<HomeworkEntity>> _fetch() async {
    final repo = ref.read(homeworkRepositoryProvider);
    final status = ref.read(homeworkStatusFilterProvider);

    var classId = ref.read(homeworkClassIdProvider);
    var sectionId = ref.read(homeworkSectionIdProvider);
    if (classId.isEmpty || sectionId.isEmpty) {
      final resolved = await resolveDefaultClassSection(ref);
      if (resolved == null) return [];
      classId = resolved.$1;
      sectionId = resolved.$2;
      ref.read(homeworkClassIdProvider.notifier).state = classId;
      ref.read(homeworkSectionIdProvider.notifier).state = sectionId;
    }

    return repo.getHomeworkByClass(
      schoolId: ref.read(currentSchoolIdProvider),
      classId: classId,
      sectionId: sectionId,
      status: status,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> setStatusFilter(HomeworkStatus? status) async {
    ref.read(homeworkStatusFilterProvider.notifier).state = status;
    await refresh();
  }

  Future<void> setClassAndSection(String classId, String sectionId) async {
    ref.read(homeworkClassIdProvider.notifier).state = classId;
    ref.read(homeworkSectionIdProvider.notifier).state = sectionId;
    await refresh();
  }
}
