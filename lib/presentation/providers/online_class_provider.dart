import 'package:edu_connect/presentation/providers/class_section_defaults.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/online_class_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Used to default to a single hardcoded 'Class 10 / Section A'. See the
// identical note in homework_provider.dart.
final onlineClassClassIdProvider = StateProvider<String>((ref) => '');
final onlineClassSectionIdProvider = StateProvider<String>((ref) => '');

final onlineClassListProvider =
    AsyncNotifierProvider<OnlineClassListNotifier, List<OnlineClassEntity>>(
      OnlineClassListNotifier.new,
    );

class OnlineClassListNotifier extends AsyncNotifier<List<OnlineClassEntity>> {
  @override
  Future<List<OnlineClassEntity>> build() => _fetch();

  Future<List<OnlineClassEntity>> _fetch() async {
    final repo = ref.read(onlineClassRepositoryProvider);
    var classId = ref.read(onlineClassClassIdProvider);
    var sectionId = ref.read(onlineClassSectionIdProvider);
    if (classId.isEmpty || sectionId.isEmpty) {
      final resolved = await resolveDefaultClassSection(ref);
      if (resolved == null) return [];
      classId = resolved.$1;
      sectionId = resolved.$2;
      ref.read(onlineClassClassIdProvider.notifier).state = classId;
      ref.read(onlineClassSectionIdProvider.notifier).state = sectionId;
    }
    return repo.getClassesByClass(
      schoolId: ref.read(currentSchoolIdProvider),
      classId: classId,
      sectionId: sectionId,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
  }

  Future<void> setClassAndSection(String classId, String sectionId) async {
    ref.read(onlineClassClassIdProvider.notifier).state = classId;
    ref.read(onlineClassSectionIdProvider.notifier).state = sectionId;
    await refresh();
  }

  Future<void> addClass(OnlineClassEntity onlineClass) async {
    final repo = ref.read(onlineClassRepositoryProvider);
    await repo.createClass(onlineClass);
    await refresh();
  }

  Future<void> setStatus(String classId, OnlineClassStatus status) async {
    final repo = ref.read(onlineClassRepositoryProvider);
    final current = state.valueOrNull?.firstWhere((c) => c.id == classId);
    if (current == null) return;
    await repo.updateClass(current.copyWith(status: status));
    await refresh();
  }

  Future<void> deleteClass(String classId) async {
    final repo = ref.read(onlineClassRepositoryProvider);
    await repo.deleteClass(classId);
    await refresh();
  }
}
