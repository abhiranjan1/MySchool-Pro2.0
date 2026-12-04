import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/notice_entity.dart';

class NoticeModel extends NoticeEntity {
  const NoticeModel({
    required super.id,
    required super.schoolId,
    required super.title,
    required super.body,
    required super.type,
    required super.priority,
    required super.publishedBy,
    required super.publishedAt,
    super.expiresAt,
    super.targetRoles = const [],
    super.targetClassIds = const [],
    super.attachments = const [],
    super.isPinned = false,
    super.metadata = const {},
  });

  factory NoticeModel.fromEntity(NoticeEntity entity) {
    return NoticeModel(
      id: entity.id,
      schoolId: entity.schoolId,
      title: entity.title,
      body: entity.body,
      type: entity.type,
      priority: entity.priority,
      publishedBy: entity.publishedBy,
      publishedAt: entity.publishedAt,
      expiresAt: entity.expiresAt,
      targetRoles: entity.targetRoles,
      targetClassIds: entity.targetClassIds,
      attachments: entity.attachments,
      isPinned: entity.isPinned,
      metadata: entity.metadata,
    );
  }

  factory NoticeModel.fromJson(Map<String, dynamic> json) {
    return NoticeModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      type:
          NoticeType.fromString(json['type'] as String?) ?? NoticeType.general,
      priority:
          NoticePriority.fromString(json['priority'] as String?) ??
          NoticePriority.normal,
      publishedBy: json['publishedBy'] as String? ?? '',
      publishedAt:
          ModelSerialization.parseDateTime(json['publishedAt']) ??
          DateTime.now(),
      expiresAt: ModelSerialization.parseDateTime(json['expiresAt']),
      targetRoles: ModelSerialization.parseStringList(json['targetRoles']),
      targetClassIds: ModelSerialization.parseStringList(
        json['targetClassIds'],
      ),
      attachments: ModelSerialization.parseStringList(json['attachments']),
      isPinned: json['isPinned'] as bool? ?? false,
      metadata: ModelSerialization.parseMetadata(json['metadata']),
    );
  }

  factory NoticeModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return NoticeModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'schoolId': schoolId,
      'title': title,
      'body': body,
      'type': type.name,
      'priority': priority.name,
      'publishedBy': publishedBy,
      'publishedAt': publishedAt.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'targetRoles': targetRoles,
      'targetClassIds': targetClassIds,
      'attachments': attachments,
      'isPinned': isPinned,
      'metadata': metadata,
    };
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'title': title,
      'body': body,
      'type': type.name,
      'priority': priority.name,
      'publishedBy': publishedBy,
      'publishedAt': ModelSerialization.toFirestoreDateTime(publishedAt),
      'expiresAt': ModelSerialization.toFirestoreDateTime(expiresAt),
      'targetRoles': targetRoles,
      'targetClassIds': targetClassIds,
      'attachments': attachments,
      'isPinned': isPinned,
      'metadata': metadata,
    };
  }

  NoticeEntity toEntity() => this;
}
