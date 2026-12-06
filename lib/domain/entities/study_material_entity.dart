/// The kind of resource a [StudyMaterialEntity] points to — drives which
/// icon the Study Materials list shows.
enum StudyMaterialType {
  document,
  video,
  link,
  other;

  static StudyMaterialType? fromString(String? value) {
    if (value == null || value.isEmpty) return null;
    final normalized = value.trim().toLowerCase();
    for (final type in StudyMaterialType.values) {
      if (type.name.toLowerCase() == normalized) return type;
    }
    return null;
  }
}

/// A note, worksheet, recording or other resource a teacher shares with a
/// class section.
class StudyMaterialEntity {
  const StudyMaterialEntity({
    required this.id,
    required this.schoolId,
    required this.classId,
    required this.sectionId,
    required this.subjectId,
    required this.title,
    required this.uploadedBy,
    required this.uploadedAt,
    required this.type,
    this.description,
    this.resourceUrl,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String classId;
  final String sectionId;
  final String subjectId;
  final String title;
  final String? description;

  /// Link to the actual resource (a Drive/YouTube/external link). Demo mode
  /// has no file-storage backend, so this is a URL rather than an uploaded
  /// binary — consistent with how `NoticeEntity.attachments` works.
  final String? resourceUrl;
  final StudyMaterialType type;
  final String uploadedBy;
  final DateTime uploadedAt;
  final Map<String, dynamic> metadata;

  StudyMaterialEntity copyWith({
    String? id,
    String? schoolId,
    String? classId,
    String? sectionId,
    String? subjectId,
    String? title,
    String? description,
    String? resourceUrl,
    StudyMaterialType? type,
    String? uploadedBy,
    DateTime? uploadedAt,
    Map<String, dynamic>? metadata,
  }) {
    return StudyMaterialEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      classId: classId ?? this.classId,
      sectionId: sectionId ?? this.sectionId,
      subjectId: subjectId ?? this.subjectId,
      title: title ?? this.title,
      description: description ?? this.description,
      resourceUrl: resourceUrl ?? this.resourceUrl,
      type: type ?? this.type,
      uploadedBy: uploadedBy ?? this.uploadedBy,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      metadata: metadata ?? this.metadata,
    );
  }
}
