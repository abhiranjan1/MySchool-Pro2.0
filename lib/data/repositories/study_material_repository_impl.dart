import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/study_material_model.dart';
import 'package:edu_connect/domain/entities/study_material_entity.dart';
import 'package:edu_connect/domain/repositories/study_material_repository.dart';

/// Firestore-backed study material repository with demo-mode fallback.
class StudyMaterialRepositoryImpl implements StudyMaterialRepository {
  StudyMaterialRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
    : _injectedFirestore = firestore,
      _useDemoMode = useDemoMode ?? AppConstants.useDemoMode;

  final FirebaseFirestore? _injectedFirestore;
  final bool _useDemoMode;

  // Resolved lazily (not in the constructor) so that merely
  // constructing this repository - which Riverpod does eagerly for
  // its provider, even while the app only ever runs in demo mode -
  // never touches Firebase. See FirebaseAuthRemoteDataSource for the
  // same fix applied to auth.
  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestoreCollections.studyMaterials);

  @override
  Future<List<StudyMaterialEntity>> getMaterialsByClass({
    required String schoolId,
    required String classId,
    required String sectionId,
  }) async {
    if (_useDemoMode) {
      final results = MockData.studyMaterials
          .where(
            (m) =>
                m.schoolId == schoolId &&
                m.classId == classId &&
                m.sectionId == sectionId,
          )
          .toList()
        ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
      return results;
    }

    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .where('classId', isEqualTo: classId)
        .where('sectionId', isEqualTo: sectionId)
        .orderBy('uploadedAt', descending: true)
        .get();
    return snapshot.docs.map(StudyMaterialModel.fromFirestore).toList();
  }

  @override
  Future<StudyMaterialEntity> createMaterial(
    StudyMaterialEntity material,
  ) async {
    if (_useDemoMode) {
      final model = StudyMaterialModel.fromEntity(material);
      MockData.studyMaterials.add(model);
      return model;
    }

    final model = StudyMaterialModel.fromEntity(material);
    final docRef = material.id.isEmpty
        ? _collection.doc()
        : _collection.doc(material.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return StudyMaterialModel.fromFirestore(created);
  }

  @override
  Future<void> deleteMaterial(String materialId) async {
    if (_useDemoMode) {
      MockData.studyMaterials.removeWhere((m) => m.id == materialId);
      return;
    }
    await _collection.doc(materialId).delete();
  }
}
