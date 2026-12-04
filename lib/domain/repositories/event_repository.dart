import 'package:edu_connect/domain/entities/school_event_entity.dart';

/// Contract for school calendar events and holidays.
abstract class EventRepository {
  Future<List<SchoolEventEntity>> getEvents({required String schoolId});

  Future<SchoolEventEntity> createEvent(SchoolEventEntity event);

  Future<SchoolEventEntity> updateEvent(SchoolEventEntity event);

  Future<void> deleteEvent(String eventId);
}
