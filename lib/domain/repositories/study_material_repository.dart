import 'package:edu_connect/domain/entities/study_material_entity.dart';

/// Contract for study materials (notes, worksheets, recordings) shared with
/// a class section.
abstract class StudyMaterialRepository {
  Future<List<StudyMaterialEntity>> getMaterialsByClass({
    required String schoolId,
    required String classId,
    required String sectionId,
  });

  Future<StudyMaterialEntity> createMaterial(StudyMaterialEntity material);

  Future<void> deleteMaterial(String materialId);
}
