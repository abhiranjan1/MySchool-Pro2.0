import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/hostel_room_model.dart';
import 'package:edu_connect/domain/entities/hostel_room_entity.dart';
import 'package:edu_connect/domain/repositories/hostel_repository.dart';

/// Firestore-backed hostel repository with demo-mode fallback.
class HostelRepositoryImpl implements HostelRepository {
  HostelRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.hostelRooms);

  @override
  Future<List<HostelRoomEntity>> getRooms({required String schoolId}) async {
    if (_useDemoMode) {
      return MockData.hostelRooms.where((r) => r.schoolId == schoolId).toList();
    }
    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('block')
        .get();
    return snapshot.docs.map(HostelRoomModel.fromFirestore).toList();
  }

  @override
  Future<HostelRoomEntity> createRoom(HostelRoomEntity room) async {
    if (_useDemoMode) {
      final model = HostelRoomModel.fromEntity(room);
      MockData.hostelRooms.add(model);
      return model;
    }
    final model = HostelRoomModel.fromEntity(room);
    final docRef = room.id.isEmpty
        ? _collection.doc()
        : _collection.doc(room.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return HostelRoomModel.fromFirestore(created);
  }

  @override
  Future<HostelRoomEntity> updateRoom(HostelRoomEntity room) async {
    if (_useDemoMode) {
      final index = MockData.hostelRooms.indexWhere((r) => r.id == room.id);
      if (index == -1) throw StateError('Room not found: ${room.id}');
      final model = HostelRoomModel.fromEntity(room);
      MockData.hostelRooms[index] = model;
      return model;
    }
    final model = HostelRoomModel.fromEntity(room);
    await _collection.doc(room.id).update(model.toFirestore());
    final updated = await _collection.doc(room.id).get();
    return HostelRoomModel.fromFirestore(updated);
  }

  @override
  Future<HostelRoomEntity> allocateStudent({
    required String roomId,
    required String studentId,
  }) async {
    if (_useDemoMode) {
      final index = MockData.hostelRooms.indexWhere((r) => r.id == roomId);
      if (index == -1) throw StateError('Room not found: $roomId');
      final room = MockData.hostelRooms[index];
      if (room.isFull) throw StateError('Room is full');
      final updated = HostelRoomModel.fromEntity(
        room.copyWith(occupantIds: [...room.occupantIds, studentId]),
      );
      MockData.hostelRooms[index] = updated;
      return updated;
    }

    final docRef = _collection.doc(roomId);
    await docRef.update({
      'occupantIds': FieldValue.arrayUnion([studentId]),
    });
    final updated = await docRef.get();
    return HostelRoomModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteRoom(String roomId) async {
    if (_useDemoMode) {
      MockData.hostelRooms.removeWhere((r) => r.id == roomId);
      return;
    }
    await _collection.doc(roomId).delete();
  }
}
