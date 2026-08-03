/// Homework or assignment issued to a class section.
enum HomeworkStatus {
  active,
  completed,
  cancelled;

  static HomeworkStatus? fromString(String? value) {
    if (value == null || value.isEmpty) return null;
    final normalized = value.trim().toLowerCase();
    for (final status in HomeworkStatus.values) {
      if (status.name.toLowerCase() == normalized) return status;
    }
    return null;
  }
}

class HomeworkEntity {
  const HomeworkEntity({
    required this.id,
    required this.schoolId,
    required this.classId,
    required this.sectionId,
    required this.subjectId,
    required this.title,
    required this.assignedBy,
    required this.assignedAt,
    required this.dueDate,
    required this.status,
    this.description,
    this.attachments = const [],
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String classId;
  final String sectionId;
  final String subjectId;
  final String title;
  final String? description;
  final String assignedBy;
  final DateTime assignedAt;
  final DateTime dueDate;
  final List<String> attachments;
  final HomeworkStatus status;
  final Map<String, dynamic> metadata;

  bool get isOverdue =>
      status == HomeworkStatus.active && dueDate.isBefore(DateTime.now());

  HomeworkEntity copyWith({
    String? id,
    String? schoolId,
    String? classId,
    String? sectionId,
    String? subjectId,
    String? title,
    String? description,
    String? assignedBy,
    DateTime? assignedAt,
    DateTime? dueDate,
    List<String>? attachments,
    HomeworkStatus? status,
    Map<String, dynamic>? metadata,
  }) {
    return HomeworkEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      classId: classId ?? this.classId,
      sectionId: sectionId ?? this.sectionId,
      subjectId: subjectId ?? this.subjectId,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedBy: assignedBy ?? this.assignedBy,
      assignedAt: assignedAt ?? this.assignedAt,
      dueDate: dueDate ?? this.dueDate,
      attachments: attachments ?? this.attachments,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
    );
  }
}
