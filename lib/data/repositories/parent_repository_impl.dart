import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/parent_model.dart';
import 'package:edu_connect/domain/entities/parent_entity.dart';
import 'package:edu_connect/domain/repositories/parent_repository.dart';

/// Firestore-backed parent repository with demo-mode fallback.
class ParentRepositoryImpl implements ParentRepository {
  ParentRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.parents);

  @override
  Future<List<ParentEntity>> getParents({
    required String schoolId,
    String? query,
  }) async {
    if (_useDemoMode) {
      var results = MockData.parents
          .where((p) => p.schoolId == schoolId)
          .toList();
      final normalized = query?.trim().toLowerCase();
      if (normalized != null && normalized.isNotEmpty) {
        results = results
            .where(
              (p) =>
                  p.fullName.toLowerCase().contains(normalized) ||
                  (p.email?.toLowerCase().contains(normalized) ?? false),
            )
            .toList();
      }
      return results;
    }

    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('firstName')
        .get();
    var results = snapshot.docs.map(ParentModel.fromFirestore).toList();
    final normalized = query?.trim().toLowerCase();
    if (normalized != null && normalized.isNotEmpty) {
      results = results
          .where((p) => p.fullName.toLowerCase().contains(normalized))
          .toList();
    }
    return results;
  }

  @override
  Future<ParentEntity?> getParentById(String parentId) async {
    if (_useDemoMode) {
      try {
        return MockData.parents.firstWhere((p) => p.id == parentId);
      } on StateError {
        return null;
      }
    }
    final doc = await _collection.doc(parentId).get();
    if (!doc.exists) return null;
    return ParentModel.fromFirestore(doc);
  }

  @override
  Future<ParentEntity> createParent(ParentEntity parent) async {
    if (_useDemoMode) {
      final model = ParentModel.fromEntity(parent);
      MockData.parents.add(model);
      return model;
    }
    final model = ParentModel.fromEntity(parent);
    final docRef = parent.id.isEmpty
        ? _collection.doc()
        : _collection.doc(parent.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return ParentModel.fromFirestore(created);
  }

  @override
  Future<ParentEntity> updateParent(ParentEntity parent) async {
    if (_useDemoMode) {
      final index = MockData.parents.indexWhere((p) => p.id == parent.id);
      if (index == -1) throw StateError('Parent not found: ${parent.id}');
      final model = ParentModel.fromEntity(parent);
      MockData.parents[index] = model;
      return model;
    }
    final model = ParentModel.fromEntity(parent);
    await _collection.doc(parent.id).update(model.toFirestore());
    final updated = await _collection.doc(parent.id).get();
    return ParentModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteParent(String parentId) async {
    if (_useDemoMode) {
      MockData.parents.removeWhere((p) => p.id == parentId);
      return;
    }
    await _collection.doc(parentId).delete();
  }
}
