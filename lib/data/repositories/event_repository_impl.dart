import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/school_event_model.dart';
import 'package:edu_connect/domain/entities/school_event_entity.dart';
import 'package:edu_connect/domain/repositories/event_repository.dart';

/// Firestore-backed event repository with demo-mode fallback.
class EventRepositoryImpl implements EventRepository {
  EventRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.events);

  @override
  Future<List<SchoolEventEntity>> getEvents({required String schoolId}) async {
    if (_useDemoMode) {
      final results = MockData.events
          .where((e) => e.schoolId == schoolId)
          .toList();
      results.sort((a, b) => a.startAt.compareTo(b.startAt));
      return results;
    }
    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .orderBy('startAt')
        .get();
    return snapshot.docs.map(SchoolEventModel.fromFirestore).toList();
  }

  @override
  Future<SchoolEventEntity> createEvent(SchoolEventEntity event) async {
    if (_useDemoMode) {
      final model = SchoolEventModel.fromEntity(event);
      MockData.events.add(model);
      return model;
    }
    final model = SchoolEventModel.fromEntity(event);
    final docRef = event.id.isEmpty
        ? _collection.doc()
        : _collection.doc(event.id);
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return SchoolEventModel.fromFirestore(created);
  }

  @override
  Future<SchoolEventEntity> updateEvent(SchoolEventEntity event) async {
    if (_useDemoMode) {
      final index = MockData.events.indexWhere((e) => e.id == event.id);
      if (index == -1) throw StateError('Event not found: ${event.id}');
      final model = SchoolEventModel.fromEntity(event);
      MockData.events[index] = model;
      return model;
    }
    final model = SchoolEventModel.fromEntity(event);
    await _collection.doc(event.id).update(model.toFirestore());
    final updated = await _collection.doc(event.id).get();
    return SchoolEventModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    if (_useDemoMode) {
      MockData.events.removeWhere((e) => e.id == eventId);
      return;
    }
    await _collection.doc(eventId).delete();
  }
}
