/// Lifecycle of a scheduled live session.
enum OnlineClassStatus {
  scheduled,
  live,
  ended,
  cancelled;

  static OnlineClassStatus? fromString(String? value) {
    if (value == null || value.isEmpty) return null;
    final normalized = value.trim().toLowerCase();
    for (final status in OnlineClassStatus.values) {
      if (status.name.toLowerCase() == normalized) return status;
    }
    return null;
  }
}

/// A scheduled (or live/ended) video session a teacher hosts for a class
/// section, with a meeting link to an external provider (Zoom/Meet/Teams) —
/// this app doesn't embed its own video calling.
class OnlineClassEntity {
  const OnlineClassEntity({
    required this.id,
    required this.schoolId,
    required this.classId,
    required this.sectionId,
    required this.subjectId,
    required this.title,
    required this.meetingUrl,
    required this.scheduledAt,
    required this.durationMinutes,
    required this.hostedBy,
    required this.status,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String classId;
  final String sectionId;
  final String subjectId;
  final String title;
  final String meetingUrl;
  final DateTime scheduledAt;
  final int durationMinutes;
  final String hostedBy;
  final OnlineClassStatus status;
  final Map<String, dynamic> metadata;

  bool get isUpcoming =>
      status == OnlineClassStatus.scheduled && scheduledAt.isAfter(DateTime.now());

  OnlineClassEntity copyWith({
    String? id,
    String? schoolId,
    String? classId,
    String? sectionId,
    String? subjectId,
    String? title,
    String? meetingUrl,
    DateTime? scheduledAt,
    int? durationMinutes,
    String? hostedBy,
    OnlineClassStatus? status,
    Map<String, dynamic>? metadata,
  }) {
    return OnlineClassEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      classId: classId ?? this.classId,
      sectionId: sectionId ?? this.sectionId,
      subjectId: subjectId ?? this.subjectId,
      title: title ?? this.title,
      meetingUrl: meetingUrl ?? this.meetingUrl,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      hostedBy: hostedBy ?? this.hostedBy,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
    );
  }
}
