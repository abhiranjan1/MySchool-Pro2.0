/// A conversation between two or more app users (parent ↔ teacher,
/// student ↔ teacher, staff group, etc).
class ChatRoomEntity {
  const ChatRoomEntity({
    required this.id,
    required this.schoolId,
    required this.memberIds,
    required this.memberNames,
    this.title,
    this.lastMessage,
    this.lastMessageAt,
    this.lastSenderId,
  });

  final String id;
  final String schoolId;

  /// User ids (see [UserEntity.id]) of everyone in this conversation.
  final List<String> memberIds;

  /// Display name for each member id, so a thread can be rendered without a
  /// separate user lookup.
  final Map<String, String> memberNames;

  /// Explicit room title (e.g. a group name). Falls back to the other
  /// member's name for a 1:1 chat when null.
  final String? title;

  final String? lastMessage;
  final DateTime? lastMessageAt;
  final String? lastSenderId;

  /// A sensible display name for [currentUserId] looking at this room.
  String displayTitle(String currentUserId) {
    if (title != null && title!.isNotEmpty) return title!;
    final others = memberIds.where((id) => id != currentUserId);
    if (others.isEmpty) return 'Me';
    return others.map((id) => memberNames[id] ?? 'Unknown').join(', ');
  }

  ChatRoomEntity copyWith({
    String? lastMessage,
    DateTime? lastMessageAt,
    String? lastSenderId,
  }) {
    return ChatRoomEntity(
      id: id,
      schoolId: schoolId,
      memberIds: memberIds,
      memberNames: memberNames,
      title: title,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      lastSenderId: lastSenderId ?? this.lastSenderId,
    );
  }
}
