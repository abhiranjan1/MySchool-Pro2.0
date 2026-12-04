import 'package:edu_connect/domain/entities/chat_message_entity.dart';
import 'package:edu_connect/domain/entities/chat_room_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Live list of chat rooms the signed-in user belongs to.
final myChatRoomsProvider = StreamProvider<List<ChatRoomEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  final repo = ref.watch(chatRepositoryProvider);
  return repo.watchRoomsForUser(user.id);
});

/// Live message feed for one room.
final roomMessagesProvider =
    StreamProvider.family<List<ChatMessageEntity>, String>((ref, roomId) {
      final repo = ref.watch(chatRepositoryProvider);
      return repo.watchMessages(roomId);
    });

/// Sends a message as the signed-in user into [roomId].
final sendChatMessageProvider =
    Provider<Future<void> Function(String roomId, String text)>((ref) {
      return (roomId, text) async {
        final user = ref.read(currentUserProvider);
        if (user == null) return;
        final repo = ref.read(chatRepositoryProvider);
        await repo.sendMessage(
          roomId: roomId,
          senderId: user.id,
          senderName: user.displayName,
          text: text,
        );
      };
    });
