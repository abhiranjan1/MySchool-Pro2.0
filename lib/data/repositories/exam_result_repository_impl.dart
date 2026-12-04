import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/exam_result_model.dart';
import 'package:edu_connect/domain/entities/exam_result_entity.dart';
import 'package:edu_connect/domain/repositories/exam_result_repository.dart';

/// Firestore-backed exam result repository with demo-mode fallback.
class ExamResultRepositoryImpl implements ExamResultRepository {
  ExamResultRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.results);

  @override
  Future<List<ExamResultEntity>> getResultsByStudent({
    required String studentId,
    String? examId,
  }) async {
    if (_useDemoMode) {
      var results = MockData.examResults
          .where((r) => r.studentId == studentId)
          .toList();
      if (examId != null) {
        results = results.where((r) => r.examId == examId).toList();
      }
      return results;
    }

    Query<Map<String, dynamic>> query = _collection.where(
      'studentId',
      isEqualTo: studentId,
    );
    if (examId != null) {
      query = query.where('examId', isEqualTo: examId);
    }
    final snapshot = await query.get();
    return snapshot.docs.map(ExamResultModel.fromFirestore).toList();
  }

  @override
  Future<List<ExamResultEntity>> getResultsByExam(String examId) async {
    if (_useDemoMode) {
      return MockData.examResults.where((r) => r.examId == examId).toList();
    }
    final snapshot = await _collection.where('examId', isEqualTo: examId).get();
    return snapshot.docs.map(ExamResultModel.fromFirestore).toList();
  }

  @override
  Future<ExamResultEntity> upsertResult(ExamResultEntity result) async {
    if (_useDemoMode) {
      final model = ExamResultModel.fromEntity(result);
      final index = MockData.examResults.indexWhere((r) => r.id == model.id);
      if (index == -1) {
        MockData.examResults.add(model);
      } else {
        MockData.examResults[index] = model;
      }
      return model;
    }

    final model = ExamResultModel.fromEntity(result);
    final docRef = result.id.isEmpty
        ? _collection.doc()
        : _collection.doc(result.id);
    await docRef.set(model.toFirestore());
    final saved = await docRef.get();
    return ExamResultModel.fromFirestore(saved);
  }

  @override
  Future<void> deleteResult(String resultId) async {
    if (_useDemoMode) {
      MockData.examResults.removeWhere((r) => r.id == resultId);
      return;
    }
    await _collection.doc(resultId).delete();
  }
}
