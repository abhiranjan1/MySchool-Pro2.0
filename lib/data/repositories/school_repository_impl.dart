import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/school_model.dart';
import 'package:edu_connect/domain/entities/school_entity.dart';
import 'package:edu_connect/domain/repositories/school_repository.dart';

/// Firestore-backed school (tenant) repository with demo-mode fallback.
///
/// Only the Super Admin panel writes here. Every other role only ever reads
/// its own school via [getSchoolById], to resolve branding and to check
/// [SchoolEntity.isAccessible] at login.
class SchoolRepositoryImpl implements SchoolRepository {
  SchoolRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
    : _injectedFirestore = firestore,
      _useDemoMode = useDemoMode ?? AppConstants.useDemoMode;

  final FirebaseFirestore? _injectedFirestore;
  final bool _useDemoMode;

  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestoreCollections.schools);

  @override
  Future<List<SchoolEntity>> getSchools() async {
    if (_useDemoMode) {
      return List.unmodifiable(MockData.schools);
    }
    final snapshot = await _collection.orderBy('name').get();
    return snapshot.docs.map(SchoolModel.fromFirestore).toList();
  }

  @override
  Future<SchoolEntity?> getSchoolById(String schoolId) async {
    if (_useDemoMode) {
      try {
        return MockData.schools.firstWhere((s) => s.id == schoolId);
      } on StateError {
        return null;
      }
    }
    final doc = await _collection.doc(schoolId).get();
    if (!doc.exists) return null;
    return SchoolModel.fromFirestore(doc);
  }

  @override
  Future<SchoolEntity> createSchool(SchoolEntity school) async {
    if (_useDemoMode) {
      final model = SchoolModel.fromEntity(
        school.id.isEmpty
            ? school.copyWith(id: 'school_${MockData.schools.length + 1}')
            : school,
      );
      MockData.schools.add(model);
      return model;
    }

    final model = SchoolModel.fromEntity(school);
    final docRef = school.id.isEmpty ? _collection.doc() : _collection.doc(school.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return SchoolModel.fromFirestore(created);
  }

  @override
  Future<SchoolEntity> updateSchool(SchoolEntity school) async {
    if (_useDemoMode) {
      final index = MockData.schools.indexWhere((s) => s.id == school.id);
      if (index == -1) throw StateError('School not found: ${school.id}');
      final model = SchoolModel.fromEntity(school);
      MockData.schools[index] = model;
      return model;
    }

    final model = SchoolModel.fromEntity(school);
    await _collection.doc(school.id).set(model.toFirestore(), SetOptions(merge: true));
    final updated = await _collection.doc(school.id).get();
    return SchoolModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteSchool(String schoolId) async {
    if (_useDemoMode) {
      MockData.schools.removeWhere((s) => s.id == schoolId);
      return;
    }
    await _collection.doc(schoolId).delete();
  }

  @override
  Future<SchoolEntity> setSchoolActive({
    required String schoolId,
    required bool isActive,
  }) async {
    final school = await getSchoolById(schoolId);
    if (school == null) throw StateError('School not found: $schoolId');
    return updateSchool(school.copyWith(isActive: isActive));
  }

  @override
  Future<SchoolEntity> addPaymentRecord({
    required String schoolId,
    required SchoolPaymentRecord record,
  }) async {
    final school = await getSchoolById(schoolId);
    if (school == null) throw StateError('School not found: $schoolId');
    return updateSchool(
      school.copyWith(
        billingHistory: [...school.billingHistory, record],
      ),
    );
  }
}
