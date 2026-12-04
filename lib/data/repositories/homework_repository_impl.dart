import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/homework_model.dart';
import 'package:edu_connect/domain/entities/homework_entity.dart';
import 'package:edu_connect/domain/repositories/homework_repository.dart';

/// Firestore-backed homework repository with demo-mode fallback.
class HomeworkRepositoryImpl implements HomeworkRepository {
  HomeworkRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.homework);

  @override
  Future<List<HomeworkEntity>> getHomeworkByClass({
    required String schoolId,
    required String classId,
    required String sectionId,
    HomeworkStatus? status,
  }) async {
    if (_useDemoMode) {
      var results = MockData.homework
          .where(
            (h) =>
                h.schoolId == schoolId &&
                h.classId == classId &&
                h.sectionId == sectionId,
          )
          .toList();
      if (status != null) {
        results = results.where((h) => h.status == status).toList();
      }
      return results;
    }

    Query<Map<String, dynamic>> query = _collection
        .where('schoolId', isEqualTo: schoolId)
        .where('classId', isEqualTo: classId)
        .where('sectionId', isEqualTo: sectionId);

    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }

    final snapshot = await query.orderBy('dueDate').get();
    return snapshot.docs.map(HomeworkModel.fromFirestore).toList();
  }

  @override
  Future<HomeworkEntity?> getHomeworkById(String homeworkId) async {
    if (_useDemoMode) {
      try {
        return MockData.homework.firstWhere((h) => h.id == homeworkId);
      } on StateError {
        return null;
      }
    }

    final doc = await _collection.doc(homeworkId).get();
    if (!doc.exists) return null;
    return HomeworkModel.fromFirestore(doc);
  }

  @override
  Future<HomeworkEntity> createHomework(HomeworkEntity homework) async {
    if (_useDemoMode) {
      final model = HomeworkModel.fromEntity(homework);
      MockData.homework.add(model);
      return model;
    }

    final model = HomeworkModel.fromEntity(homework);
    final docRef = homework.id.isEmpty
        ? _collection.doc()
        : _collection.doc(homework.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return HomeworkModel.fromFirestore(created);
  }

  @override
  Future<HomeworkEntity> updateHomework(HomeworkEntity homework) async {
    if (_useDemoMode) {
      final index = MockData.homework.indexWhere((h) => h.id == homework.id);
      if (index == -1) throw StateError('Homework not found: ${homework.id}');
      final model = HomeworkModel.fromEntity(homework);
      MockData.homework[index] = model;
      return model;
    }

    final model = HomeworkModel.fromEntity(homework);
    await _collection.doc(homework.id).update(model.toFirestore());
    final updated = await _collection.doc(homework.id).get();
    return HomeworkModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteHomework(String homeworkId) async {
    if (_useDemoMode) {
      MockData.homework.removeWhere((h) => h.id == homeworkId);
      return;
    }
    await _collection.doc(homeworkId).delete();
  }
}
