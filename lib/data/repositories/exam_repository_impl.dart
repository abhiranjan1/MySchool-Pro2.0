import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/exam_model.dart';
import 'package:edu_connect/domain/entities/exam_entity.dart';
import 'package:edu_connect/domain/repositories/exam_repository.dart';

/// Firestore-backed exam repository with demo-mode fallback.
class ExamRepositoryImpl implements ExamRepository {
  ExamRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.exams);

  @override
  Future<List<ExamEntity>> getExams({
    required String schoolId,
    String? classId,
    ExamStatus? status,
  }) async {
    if (_useDemoMode) {
      var results = MockData.exams
          .where((e) => e.schoolId == schoolId)
          .toList();
      if (classId != null) {
        results = results.where((e) => e.classId == classId).toList();
      }
      if (status != null) {
        results = results.where((e) => e.status == status).toList();
      }
      results.sort((a, b) => a.startDate.compareTo(b.startDate));
      return results;
    }

    Query<Map<String, dynamic>> query = _collection.where(
      'schoolId',
      isEqualTo: schoolId,
    );
    if (classId != null) {
      query = query.where('classId', isEqualTo: classId);
    }
    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }
    query = query.orderBy('startDate');

    final snapshot = await query.get();
    return snapshot.docs.map(ExamModel.fromFirestore).toList();
  }

  @override
  Future<ExamEntity?> getExamById(String examId) async {
    if (_useDemoMode) {
      try {
        return MockData.exams.firstWhere((e) => e.id == examId);
      } on StateError {
        return null;
      }
    }
    final doc = await _collection.doc(examId).get();
    if (!doc.exists) return null;
    return ExamModel.fromFirestore(doc);
  }

  @override
  Future<ExamEntity> createExam(ExamEntity exam) async {
    if (_useDemoMode) {
      final model = ExamModel.fromEntity(exam);
      MockData.exams.add(model);
      return model;
    }
    final model = ExamModel.fromEntity(exam);
    final docRef = exam.id.isEmpty
        ? _collection.doc()
        : _collection.doc(exam.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return ExamModel.fromFirestore(created);
  }

  @override
  Future<ExamEntity> updateExam(ExamEntity exam) async {
    if (_useDemoMode) {
      final index = MockData.exams.indexWhere((e) => e.id == exam.id);
      if (index == -1) throw StateError('Exam not found: ${exam.id}');
      final model = ExamModel.fromEntity(exam);
      MockData.exams[index] = model;
      return model;
    }
    final model = ExamModel.fromEntity(exam);
    await _collection.doc(exam.id).update(model.toFirestore());
    final updated = await _collection.doc(exam.id).get();
    return ExamModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteExam(String examId) async {
    if (_useDemoMode) {
      MockData.exams.removeWhere((e) => e.id == examId);
      return;
    }
    await _collection.doc(examId).delete();
  }
}
