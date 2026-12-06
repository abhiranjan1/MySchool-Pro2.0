import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/online_class_model.dart';
import 'package:edu_connect/domain/entities/online_class_entity.dart';
import 'package:edu_connect/domain/repositories/online_class_repository.dart';

/// Firestore-backed online-class repository with demo-mode fallback.
class OnlineClassRepositoryImpl implements OnlineClassRepository {
  OnlineClassRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.onlineClasses);

  @override
  Future<List<OnlineClassEntity>> getClassesByClass({
    required String schoolId,
    required String classId,
    required String sectionId,
  }) async {
    if (_useDemoMode) {
      final results = MockData.onlineClasses
          .where(
            (c) =>
                c.schoolId == schoolId &&
                c.classId == classId &&
                c.sectionId == sectionId,
          )
          .toList()
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
      return results;
    }

    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .where('classId', isEqualTo: classId)
        .where('sectionId', isEqualTo: sectionId)
        .orderBy('scheduledAt')
        .get();
    return snapshot.docs.map(OnlineClassModel.fromFirestore).toList();
  }

  @override
  Future<OnlineClassEntity> createClass(OnlineClassEntity onlineClass) async {
    if (_useDemoMode) {
      final model = OnlineClassModel.fromEntity(onlineClass);
      MockData.onlineClasses.add(model);
      return model;
    }

    final model = OnlineClassModel.fromEntity(onlineClass);
    final docRef = onlineClass.id.isEmpty
        ? _collection.doc()
        : _collection.doc(onlineClass.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return OnlineClassModel.fromFirestore(created);
  }

  @override
  Future<OnlineClassEntity> updateClass(OnlineClassEntity onlineClass) async {
    if (_useDemoMode) {
      final index = MockData.onlineClasses.indexWhere(
        (c) => c.id == onlineClass.id,
      );
      if (index == -1) {
        throw StateError('Online class not found: ${onlineClass.id}');
      }
      final model = OnlineClassModel.fromEntity(onlineClass);
      MockData.onlineClasses[index] = model;
      return model;
    }

    final model = OnlineClassModel.fromEntity(onlineClass);
    await _collection.doc(onlineClass.id).update(model.toFirestore());
    final updated = await _collection.doc(onlineClass.id).get();
    return OnlineClassModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteClass(String classId) async {
    if (_useDemoMode) {
      MockData.onlineClasses.removeWhere((c) => c.id == classId);
      return;
    }
    await _collection.doc(classId).delete();
  }
}
