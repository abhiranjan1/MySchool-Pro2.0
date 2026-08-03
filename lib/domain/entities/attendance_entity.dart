/// Daily attendance record for a student.
enum AttendanceStatus {
  present,
  absent,
  late,
  halfDay,
  excused;

  static AttendanceStatus? fromString(String? value) {
    if (value == null || value.isEmpty) return null;
    final normalized = value.trim().toLowerCase().replaceAll(' ', '');
    for (final status in AttendanceStatus.values) {
      if (status.name.toLowerCase() == normalized) return status;
    }
    if (normalized == 'halfday') return AttendanceStatus.halfDay;
    return null;
  }
}

class AttendanceEntity {
  const AttendanceEntity({
    required this.id,
    required this.studentId,
    required this.classId,
    required this.sectionId,
    required this.schoolId,
    required this.date,
    required this.status,
    required this.markedAt,
    this.markedBy,
    this.remarks,
    this.metadata = const {},
  });

  final String id;
  final String studentId;
  final String classId;
  final String sectionId;
  final String schoolId;
  final DateTime date;
  final AttendanceStatus status;
  final String? markedBy;
  final DateTime markedAt;
  final String? remarks;
  final Map<String, dynamic> metadata;

  AttendanceEntity copyWith({
    String? id,
    String? studentId,
    String? classId,
    String? sectionId,
    String? schoolId,
    DateTime? date,
    AttendanceStatus? status,
    String? markedBy,
    DateTime? markedAt,
    String? remarks,
    Map<String, dynamic>? metadata,
  }) {
    return AttendanceEntity(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      classId: classId ?? this.classId,
      sectionId: sectionId ?? this.sectionId,
      schoolId: schoolId ?? this.schoolId,
      date: date ?? this.date,
      status: status ?? this.status,
      markedBy: markedBy ?? this.markedBy,
      markedAt: markedAt ?? this.markedAt,
      remarks: remarks ?? this.remarks,
      metadata: metadata ?? this.metadata,
    );
  }
}
