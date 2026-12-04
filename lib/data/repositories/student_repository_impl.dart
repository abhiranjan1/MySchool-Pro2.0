import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/student_model.dart';
import 'package:edu_connect/domain/entities/student_entity.dart';
import 'package:edu_connect/domain/repositories/student_repository.dart';

/// Firestore-backed student repository with demo-mode fallback.
class StudentRepositoryImpl implements StudentRepository {
  StudentRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.students);

  @override
  Future<List<StudentEntity>> getStudents({
    required String schoolId,
    String? classId,
    String? sectionId,
    int? limit,
    String? startAfterId,
  }) async {
    if (_useDemoMode) {
      var results = MockData.students
          .where((s) => s.schoolId == schoolId)
          .toList();
      if (classId != null) {
        results = results.where((s) => s.classId == classId).toList();
      }
      if (sectionId != null) {
        results = results.where((s) => s.sectionId == sectionId).toList();
      }
      if (limit != null && results.length > limit) {
        results = results.take(limit).toList();
      }
      return results;
    }

    Query<Map<String, dynamic>> query = _collection.where(
      'schoolId',
      isEqualTo: schoolId,
    );

    if (classId != null) {
      query = query.where('classId', isEqualTo: classId);
    }
    if (sectionId != null) {
      query = query.where('sectionId', isEqualTo: sectionId);
    }

    query = query.orderBy('firstName');
    if (limit != null) {
      query = query.limit(limit);
    }

    final snapshot = await query.get();
    return snapshot.docs.map(StudentModel.fromFirestore).toList();
  }

  @override
  Future<StudentEntity?> getStudentById(String studentId) async {
    if (_useDemoMode) {
      try {
        return MockData.students.firstWhere((s) => s.id == studentId);
      } on StateError {
        return null;
      }
    }

    final doc = await _collection.doc(studentId).get();
    if (!doc.exists) return null;
    return StudentModel.fromFirestore(doc);
  }

  @override
  Future<StudentEntity> createStudent(StudentEntity student) async {
    if (_useDemoMode) {
      final model = StudentModel.fromEntity(student);
      MockData.students.add(model);
      return model;
    }

    final model = StudentModel.fromEntity(student);
    final docRef = student.id.isEmpty
        ? _collection.doc()
        : _collection.doc(student.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return StudentModel.fromFirestore(created);
  }

  @override
  Future<StudentEntity> updateStudent(StudentEntity student) async {
    if (_useDemoMode) {
      final index = MockData.students.indexWhere((s) => s.id == student.id);
      if (index == -1) throw StateError('Student not found: ${student.id}');
      final model = StudentModel.fromEntity(student);
      MockData.students[index] = model;
      return model;
    }

    final model = StudentModel.fromEntity(student);
    await _collection.doc(student.id).update(model.toFirestore());
    final updated = await _collection.doc(student.id).get();
    return StudentModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteStudent(String studentId) async {
    if (_useDemoMode) {
      MockData.students.removeWhere((s) => s.id == studentId);
      return;
    }
    await _collection.doc(studentId).delete();
  }

  @override
  Future<List<StudentEntity>> searchStudents({
    required String schoolId,
    required String query,
    int limit = 20,
  }) async {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return getStudents(schoolId: schoolId, limit: limit);
    }

    if (_useDemoMode) {
      return MockData.students
          .where((s) => s.schoolId == schoolId)
          .where(
            (s) =>
                s.fullName.toLowerCase().contains(normalizedQuery) ||
                s.admissionNumber.toLowerCase().contains(normalizedQuery) ||
                (s.rollNumber?.toLowerCase().contains(normalizedQuery) ??
                    false),
          )
          .take(limit)
          .toList();
    }

    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('firstName')
        .limit(AppConstants.maxPageSize)
        .get();

    return snapshot.docs
        .map(StudentModel.fromFirestore)
        .where(
          (s) =>
              s.fullName.toLowerCase().contains(normalizedQuery) ||
              s.admissionNumber.toLowerCase().contains(normalizedQuery),
        )
        .take(limit)
        .toList();
  }
}
