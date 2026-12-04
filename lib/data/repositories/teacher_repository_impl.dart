import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/teacher_model.dart';
import 'package:edu_connect/domain/entities/teacher_entity.dart';
import 'package:edu_connect/domain/repositories/teacher_repository.dart';

/// Firestore-backed teacher repository with demo-mode fallback.
class TeacherRepositoryImpl implements TeacherRepository {
  TeacherRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.teachers);

  @override
  Future<List<TeacherEntity>> getTeachers({
    required String schoolId,
    String? classId,
    String? sectionId,
    int? limit,
    String? startAfterId,
  }) async {
    if (_useDemoMode) {
      var results = MockData.teachers
          .where((t) => t.schoolId == schoolId)
          .toList();
      if (classId != null) {
        results = results.where((t) => t.classIds.contains(classId)).toList();
      }
      if (sectionId != null) {
        results = results
            .where((t) => t.sectionIds.contains(sectionId))
            .toList();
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
      query = query.where('classIds', arrayContains: classId);
    }
    if (sectionId != null) {
      query = query.where('sectionIds', arrayContains: sectionId);
    }

    query = query.orderBy('firstName');
    if (limit != null) {
      query = query.limit(limit);
    }

    final snapshot = await query.get();
    return snapshot.docs.map(TeacherModel.fromFirestore).toList();
  }

  @override
  Future<TeacherEntity?> getTeacherById(String teacherId) async {
    if (_useDemoMode) {
      try {
        return MockData.teachers.firstWhere((t) => t.id == teacherId);
      } on StateError {
        return null;
      }
    }

    final doc = await _collection.doc(teacherId).get();
    if (!doc.exists) return null;
    return TeacherModel.fromFirestore(doc);
  }

  @override
  Future<TeacherEntity> createTeacher(TeacherEntity teacher) async {
    if (_useDemoMode) {
      final model = TeacherModel.fromEntity(teacher);
      MockData.teachers.add(model);
      return model;
    }

    final model = TeacherModel.fromEntity(teacher);
    final docRef = teacher.id.isEmpty
        ? _collection.doc()
        : _collection.doc(teacher.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return TeacherModel.fromFirestore(created);
  }

  @override
  Future<TeacherEntity> updateTeacher(TeacherEntity teacher) async {
    if (_useDemoMode) {
      final index = MockData.teachers.indexWhere((t) => t.id == teacher.id);
      if (index == -1) throw StateError('Teacher not found: ${teacher.id}');
      final model = TeacherModel.fromEntity(teacher);
      MockData.teachers[index] = model;
      return model;
    }

    final model = TeacherModel.fromEntity(teacher);
    await _collection.doc(teacher.id).update(model.toFirestore());
    final updated = await _collection.doc(teacher.id).get();
    return TeacherModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteTeacher(String teacherId) async {
    if (_useDemoMode) {
      MockData.teachers.removeWhere((t) => t.id == teacherId);
      return;
    }
    await _collection.doc(teacherId).delete();
  }

  @override
  Future<List<TeacherEntity>> searchTeachers({
    required String schoolId,
    required String query,
    int limit = 20,
  }) async {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return getTeachers(schoolId: schoolId, limit: limit);
    }

    if (_useDemoMode) {
      return MockData.teachers
          .where((t) => t.schoolId == schoolId)
          .where(
            (t) =>
                t.fullName.toLowerCase().contains(normalizedQuery) ||
                t.employeeId.toLowerCase().contains(normalizedQuery) ||
                t.subjects.any(
                  (s) => s.toLowerCase().contains(normalizedQuery),
                ),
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
        .map(TeacherModel.fromFirestore)
        .where(
          (t) =>
              t.fullName.toLowerCase().contains(normalizedQuery) ||
              t.employeeId.toLowerCase().contains(normalizedQuery),
        )
        .take(limit)
        .toList();
  }
}
