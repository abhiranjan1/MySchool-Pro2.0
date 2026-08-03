/// Examination or assessment scheduled for a class.
enum ExamStatus {
  scheduled,
  ongoing,
  completed,
  cancelled,
  published;

  static ExamStatus? fromString(String? value) {
    if (value == null || value.isEmpty) return null;
    final normalized = value.trim().toLowerCase();
    for (final status in ExamStatus.values) {
      if (status.name.toLowerCase() == normalized) return status;
    }
    return null;
  }
}

class ExamEntity {
  const ExamEntity({
    required this.id,
    required this.schoolId,
    required this.name,
    required this.type,
    required this.classId,
    required this.startDate,
    required this.endDate,
    required this.totalMarks,
    required this.passingMarks,
    required this.status,
    this.subjectId,
    this.academicYear,
    this.term,
    this.instructions,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String name;
  final String type;
  final String classId;
  final String? subjectId;
  final DateTime startDate;
  final DateTime endDate;
  final double totalMarks;
  final double passingMarks;
  final ExamStatus status;
  final String? academicYear;
  final String? term;
  final String? instructions;
  final Map<String, dynamic> metadata;

  bool get isUpcoming => startDate.isAfter(DateTime.now());

  ExamEntity copyWith({
    String? id,
    String? schoolId,
    String? name,
    String? type,
    String? classId,
    String? subjectId,
    DateTime? startDate,
    DateTime? endDate,
    double? totalMarks,
    double? passingMarks,
    ExamStatus? status,
    String? academicYear,
    String? term,
    String? instructions,
    Map<String, dynamic>? metadata,
  }) {
    return ExamEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      name: name ?? this.name,
      type: type ?? this.type,
      classId: classId ?? this.classId,
      subjectId: subjectId ?? this.subjectId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalMarks: totalMarks ?? this.totalMarks,
      passingMarks: passingMarks ?? this.passingMarks,
      status: status ?? this.status,
      academicYear: academicYear ?? this.academicYear,
      term: term ?? this.term,
      instructions: instructions ?? this.instructions,
      metadata: metadata ?? this.metadata,
    );
  }
}
