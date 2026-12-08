import 'package:edu_connect/presentation/providers/class_section_defaults.dart';
import 'package:edu_connect/presentation/providers/current_school_provider.dart';
import 'package:edu_connect/domain/entities/study_material_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Used to default to a single hardcoded 'Class 10 / Section A'. See the
// identical note in homework_provider.dart.
final studyMaterialClassIdProvider = StateProvider<String>((ref) => '');
final studyMaterialSectionIdProvider = StateProvider<String>((ref) => '');

final studyMaterialListProvider =
    AsyncNotifierProvider<StudyMaterialListNotifier, List<StudyMaterialEntity>>(
      StudyMaterialListNotifier.new,
    );

class StudyMaterialListNotifier extends AsyncNotifier<List<StudyMaterialEntity>> {
  @override
  Future<List<StudyMaterialEntity>> build() => _fetch();

  Future<List<StudyMaterialEntity>> _fetch() async {
    final repo = ref.read(studyMaterialRepositoryProvider);
    var classId = ref.read(studyMaterialClassIdProvider);
    var sectionId = ref.read(studyMaterialSectionIdProvider);
    if (classId.isEmpty || sectionId.isEmpty) {
      final resolved = await resolveDefaultClassSection(ref);
      if (resolved == null) return [];
      classId = resolved.$1;
      sectionId = resolved.$2;
      ref.read(studyMaterialClassIdProvider.notifier).state = classId;
      ref.read(studyMaterialSectionIdProvider.notifier).state = sectionId;
    }
    return repo.getMaterialsByClass(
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
    ref.read(studyMaterialClassIdProvider.notifier).state = classId;
    ref.read(studyMaterialSectionIdProvider.notifier).state = sectionId;
    await refresh();
  }

  Future<void> addMaterial(StudyMaterialEntity material) async {
    final repo = ref.read(studyMaterialRepositoryProvider);
    await repo.createMaterial(material);
    await refresh();
  }

  Future<void> deleteMaterial(String materialId) async {
    final repo = ref.read(studyMaterialRepositoryProvider);
    await repo.deleteMaterial(materialId);
    await refresh();
  }
}
