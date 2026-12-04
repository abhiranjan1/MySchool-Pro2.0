/// A school calendar event or holiday.
class SchoolEventEntity {
  const SchoolEventEntity({
    required this.id,
    required this.schoolId,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.type,
    this.description,
    this.location,
    this.registrationCount = 0,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String title;
  final String? description;
  final String? location;
  final DateTime startAt;
  final DateTime endAt;
  final String type; // sports, academic, cultural, seminar, holiday
  final int registrationCount;
  final Map<String, dynamic> metadata;

  bool get isHoliday => type == 'holiday';

  SchoolEventEntity copyWith({
    String? id,
    String? schoolId,
    String? title,
    String? description,
    String? location,
    DateTime? startAt,
    DateTime? endAt,
    String? type,
    int? registrationCount,
    Map<String, dynamic>? metadata,
  }) {
    return SchoolEventEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      type: type ?? this.type,
      registrationCount: registrationCount ?? this.registrationCount,
      metadata: metadata ?? this.metadata,
    );
  }
}
