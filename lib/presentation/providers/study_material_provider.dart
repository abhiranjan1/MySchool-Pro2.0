import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/domain/entities/study_material_entity.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final studyMaterialListProvider =
    AsyncNotifierProvider<StudyMaterialListNotifier, List<StudyMaterialEntity>>(
      StudyMaterialListNotifier.new,
    );

class StudyMaterialListNotifier extends AsyncNotifier<List<StudyMaterialEntity>> {
  @override
  Future<List<StudyMaterialEntity>> build() => _fetch();

  Future<List<StudyMaterialEntity>> _fetch() async {
    final repo = ref.read(studyMaterialRepositoryProvider);
    return repo.getMaterialsByClass(
      schoolId: MockData.schoolId,
      classId: MockData.class10Id,
      sectionId: MockData.sectionAId,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetch());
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
