import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/data/models/user_model.dart';
import 'package:edu_connect/domain/entities/chat_room_entity.dart';

class ChatRoomModel extends ChatRoomEntity {
  const ChatRoomModel({
    required super.id,
    required super.schoolId,
    required super.memberIds,
    required super.memberNames,
    super.title,
    super.lastMessage,
    super.lastMessageAt,
    super.lastSenderId,
  });

  factory ChatRoomModel.fromEntity(ChatRoomEntity entity) {
    return ChatRoomModel(
      id: entity.id,
      schoolId: entity.schoolId,
      memberIds: entity.memberIds,
      memberNames: entity.memberNames,
      title: entity.title,
      lastMessage: entity.lastMessage,
      lastMessageAt: entity.lastMessageAt,
      lastSenderId: entity.lastSenderId,
    );
  }

  factory ChatRoomModel.fromJson(Map<String, dynamic> json) {
    return ChatRoomModel(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      memberIds: (json['memberIds'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      memberNames: (json['memberNames'] as Map<String, dynamic>? ?? {}).map(
        (key, value) => MapEntry(key, value as String),
      ),
      title: json['title'] as String?,
      lastMessage: json['lastMessage'] as String?,
      lastMessageAt: ModelSerialization.parseDateTime(json['lastMessageAt']),
      lastSenderId: json['lastSenderId'] as String?,
    );
  }

  factory ChatRoomModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    return ChatRoomModel.fromJson({...data, 'id': doc.id});
  }

  Map<String, dynamic> toFirestore() {
    return {
      'schoolId': schoolId,
      'memberIds': memberIds,
      'memberNames': memberNames,
      'title': title,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt == null
          ? null
          : ModelSerialization.toFirestoreDateTime(lastMessageAt!),
      'lastSenderId': lastSenderId,
    };
  }
}
