import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/staff_model.dart';
import 'package:edu_connect/domain/entities/staff_entity.dart';
import 'package:edu_connect/domain/repositories/staff_repository.dart';

/// Firestore-backed staff repository with demo-mode fallback.
class StaffRepositoryImpl implements StaffRepository {
  StaffRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.staff);

  @override
  Future<List<StaffEntity>> getStaff({
    required String schoolId,
    String? role,
  }) async {
    if (_useDemoMode) {
      var results = MockData.staff
          .where((s) => s.schoolId == schoolId)
          .toList();
      if (role != null) {
        results = results.where((s) => s.role == role).toList();
      }
      return results;
    }

    Query<Map<String, dynamic>> query = _collection.where(
      'schoolId',
      isEqualTo: schoolId,
    );
    if (role != null) {
      query = query.where('role', isEqualTo: role);
    }
    final snapshot = await query.orderBy('name').get();
    return snapshot.docs.map(StaffModel.fromFirestore).toList();
  }

  @override
  Future<StaffEntity> createStaff(StaffEntity staff) async {
    if (_useDemoMode) {
      final model = StaffModel.fromEntity(staff);
      MockData.staff.add(model);
      return model;
    }
    final model = StaffModel.fromEntity(staff);
    final docRef = staff.id.isEmpty
        ? _collection.doc()
        : _collection.doc(staff.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return StaffModel.fromFirestore(created);
  }

  @override
  Future<StaffEntity> updateStaff(StaffEntity staff) async {
    if (_useDemoMode) {
      final index = MockData.staff.indexWhere((s) => s.id == staff.id);
      if (index == -1) throw StateError('Staff not found: ${staff.id}');
      final model = StaffModel.fromEntity(staff);
      MockData.staff[index] = model;
      return model;
    }
    final model = StaffModel.fromEntity(staff);
    await _collection.doc(staff.id).update(model.toFirestore());
    final updated = await _collection.doc(staff.id).get();
    return StaffModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteStaff(String staffId) async {
    if (_useDemoMode) {
      MockData.staff.removeWhere((s) => s.id == staffId);
      return;
    }
    await _collection.doc(staffId).delete();
  }
}
