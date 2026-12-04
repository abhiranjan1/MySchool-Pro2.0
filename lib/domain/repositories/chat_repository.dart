import 'package:edu_connect/domain/entities/chat_message_entity.dart';
import 'package:edu_connect/domain/entities/chat_room_entity.dart';

/// Contract for parent/teacher/student messaging.
abstract class ChatRepository {
  /// Live list of rooms [userId] belongs to, newest activity first.
  Stream<List<ChatRoomEntity>> watchRoomsForUser(String userId);

  /// Live message feed for a single room, oldest first.
  Stream<List<ChatMessageEntity>> watchMessages(String roomId);

  /// Finds the existing 1:1 room between the two users, or creates one.
  Future<ChatRoomEntity> getOrCreateDirectRoom({
    required String schoolId,
    required String userAId,
    required String userAName,
    required String userBId,
    required String userBName,
  });

  Future<ChatMessageEntity> sendMessage({
    required String roomId,
    required String senderId,
    required String senderName,
    required String text,
  });
}
