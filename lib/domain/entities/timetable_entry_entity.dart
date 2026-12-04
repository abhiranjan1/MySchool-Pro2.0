/// A single period slot in a class section's weekly timetable.
class TimetableEntryEntity {
  const TimetableEntryEntity({
    required this.id,
    required this.schoolId,
    required this.classId,
    required this.sectionId,
    required this.day,
    required this.period,
    required this.subject,
    this.teacherId,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String classId;
  final String sectionId;

  /// 0 = Monday ... 4 = Friday.
  final int day;

  /// 1-indexed period number within the day.
  final int period;
  final String subject;
  final String? teacherId;
  final Map<String, dynamic> metadata;

  TimetableEntryEntity copyWith({
    String? id,
    String? schoolId,
    String? classId,
    String? sectionId,
    int? day,
    int? period,
    String? subject,
    String? teacherId,
    Map<String, dynamic>? metadata,
  }) {
    return TimetableEntryEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      classId: classId ?? this.classId,
      sectionId: sectionId ?? this.sectionId,
      day: day ?? this.day,
      period: period ?? this.period,
      subject: subject ?? this.subject,
      teacherId: teacherId ?? this.teacherId,
      metadata: metadata ?? this.metadata,
    );
  }
}
