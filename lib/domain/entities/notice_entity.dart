/// School-wide or targeted notice/announcement.
enum NoticeType {
  general,
  academic,
  event,
  holiday,
  emergency,
  fee;

  static NoticeType? fromString(String? value) {
    if (value == null || value.isEmpty) return null;
    final normalized = value.trim().toLowerCase();
    for (final type in NoticeType.values) {
      if (type.name.toLowerCase() == normalized) return type;
    }
    return null;
  }
}

enum NoticePriority {
  low,
  normal,
  high,
  urgent;

  static NoticePriority? fromString(String? value) {
    if (value == null || value.isEmpty) return null;
    final normalized = value.trim().toLowerCase();
    for (final priority in NoticePriority.values) {
      if (priority.name.toLowerCase() == normalized) return priority;
    }
    return null;
  }
}

class NoticeEntity {
  const NoticeEntity({
    required this.id,
    required this.schoolId,
    required this.title,
    required this.body,
    required this.type,
    required this.priority,
    required this.publishedBy,
    required this.publishedAt,
    this.expiresAt,
    this.targetRoles = const [],
    this.targetClassIds = const [],
    this.attachments = const [],
    this.isPinned = false,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  final String title;
  final String body;
  final NoticeType type;
  final NoticePriority priority;
  final String publishedBy;
  final DateTime publishedAt;
  final DateTime? expiresAt;
  final List<String> targetRoles;
  final List<String> targetClassIds;
  final List<String> attachments;
  final bool isPinned;
  final Map<String, dynamic> metadata;

  bool get isExpired =>
      expiresAt != null && expiresAt!.isBefore(DateTime.now());

  NoticeEntity copyWith({
    String? id,
    String? schoolId,
    String? title,
    String? body,
    NoticeType? type,
    NoticePriority? priority,
    String? publishedBy,
    DateTime? publishedAt,
    DateTime? expiresAt,
    List<String>? targetRoles,
    List<String>? targetClassIds,
    List<String>? attachments,
    bool? isPinned,
    Map<String, dynamic>? metadata,
  }) {
    return NoticeEntity(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      publishedBy: publishedBy ?? this.publishedBy,
      publishedAt: publishedAt ?? this.publishedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      targetRoles: targetRoles ?? this.targetRoles,
      targetClassIds: targetClassIds ?? this.targetClassIds,
      attachments: attachments ?? this.attachments,
      isPinned: isPinned ?? this.isPinned,
      metadata: metadata ?? this.metadata,
    );
  }
}
