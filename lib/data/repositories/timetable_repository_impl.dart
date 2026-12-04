import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/timetable_entry_model.dart';
import 'package:edu_connect/domain/entities/timetable_entry_entity.dart';
import 'package:edu_connect/domain/repositories/timetable_repository.dart';

/// Firestore-backed timetable repository with demo-mode fallback.
class TimetableRepositoryImpl implements TimetableRepository {
  TimetableRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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
      _firestore.collection(FirestoreCollections.timetables);

  @override
  Future<List<TimetableEntryEntity>> getEntries({
    required String schoolId,
    required String classId,
    required String sectionId,
  }) async {
    if (_useDemoMode) {
      return MockData.timetableEntries
          .where(
            (e) =>
                e.schoolId == schoolId &&
                e.classId == classId &&
                e.sectionId == sectionId,
          )
          .toList();
    }

    final snapshot = await _collection
        .where('schoolId', isEqualTo: schoolId)
        .where('classId', isEqualTo: classId)
        .where('sectionId', isEqualTo: sectionId)
        .get();
    return snapshot.docs.map(TimetableEntryModel.fromFirestore).toList();
  }

  @override
  Future<TimetableEntryEntity> upsertEntry(TimetableEntryEntity entry) async {
    if (_useDemoMode) {
      final index = MockData.timetableEntries.indexWhere(
        (e) =>
            e.classId == entry.classId &&
            e.sectionId == entry.sectionId &&
            e.day == entry.day &&
            e.period == entry.period,
      );
      final model = TimetableEntryModel.fromEntity(entry);
      if (index == -1) {
        MockData.timetableEntries.add(model);
      } else {
        MockData.timetableEntries[index] = model;
      }
      return model;
    }

    final model = TimetableEntryModel.fromEntity(entry);
    final docRef = entry.id.isEmpty
        ? _collection.doc()
        : _collection.doc(entry.id);
    await docRef.set(model.toFirestore());
    final saved = await docRef.get();
    return TimetableEntryModel.fromFirestore(saved);
  }

  @override
  Future<void> deleteEntry(String entryId) async {
    if (_useDemoMode) {
      MockData.timetableEntries.removeWhere((e) => e.id == entryId);
      return;
    }
    await _collection.doc(entryId).delete();
  }
}
