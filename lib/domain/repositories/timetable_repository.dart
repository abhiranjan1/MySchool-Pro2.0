import 'package:edu_connect/domain/entities/timetable_entry_entity.dart';

/// Contract for class-section weekly timetable entries.
abstract class TimetableRepository {
  Future<List<TimetableEntryEntity>> getEntries({
    required String schoolId,
    required String classId,
    required String sectionId,
  });

  Future<TimetableEntryEntity> upsertEntry(TimetableEntryEntity entry);

  Future<void> deleteEntry(String entryId);
}
