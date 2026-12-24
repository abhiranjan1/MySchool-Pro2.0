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
      if (room.occupantIds.contains(studentId)) return room;
      if (room.isFull) throw StateError('Room is full');
      final updated = HostelRoomModel.fromEntity(
        room.copyWith(occupantIds: [...room.occupantIds, studentId]),
      );
      MockData.hostelRooms[index] = updated;
      return updated;
    }

    // The previous implementation just did
    // `docRef.update({'occupantIds': FieldValue.arrayUnion([studentId])})`
    // with NO capacity check at all on this (real-Firestore) path - unlike
    // the demo-mode branch above, which does check `room.isFull` - and no
    // transaction. Two concurrent allocations into a room with one bed
    // left (two admins, or one admin double-tapping) could both succeed
    // and silently overbook the room, since arrayUnion only dedupes an
    // already-present id; it never rejects a write once
    // occupantIds.length >= capacity. Wrapped in a transaction that
    // re-reads the room and enforces capacity against what's actually
    // committed right now before writing.
    final docRef = _collection.doc(roomId);
    return _firestore.runTransaction<HostelRoomEntity>((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        throw StateError('Room not found: $roomId');
      }
      final room = HostelRoomModel.fromFirestore(snapshot);
      if (room.occupantIds.contains(studentId)) {
        // Already allocated - idempotent no-op instead of a duplicate entry.
        return room;
      }
      if (room.isFull) {
        throw StateError('Room is full');
      }
      final updated = HostelRoomModel.fromEntity(
        room.copyWith(occupantIds: [...room.occupantIds, studentId]),
      );
      transaction.update(docRef, updated.toFirestore());
      return updated;
    });
  }

  @override
  Future<void> deallocateStudent({
    required String roomId,
    required String studentId,
  }) async {
    if (_useDemoMode) {
      final index = MockData.hostelRooms.indexWhere((r) => r.id == roomId);
      if (index == -1) throw StateError('Room not found: $roomId');
      final room = MockData.hostelRooms[index];
      MockData.hostelRooms[index] = HostelRoomModel.fromEntity(
        room.copyWith(
          occupantIds: room.occupantIds.where((id) => id != studentId).toList(),
        ),
      );
      return;
    }
    await _collection.doc(roomId).update({
      'occupantIds': FieldValue.arrayRemove([studentId]),
    });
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
