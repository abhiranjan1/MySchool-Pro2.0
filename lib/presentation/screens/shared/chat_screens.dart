import 'package:edu_connect/core/theme/app_colors.dart';
import 'package:edu_connect/core/widgets/empty_state.dart';
import 'package:edu_connect/core/widgets/glass_card.dart';
import 'package:edu_connect/core/widgets/shimmer_loading.dart';
import 'package:edu_connect/domain/entities/chat_message_entity.dart';
import 'package:edu_connect/presentation/providers/auth_provider.dart';
import 'package:edu_connect/presentation/providers/chat_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// List of the signed-in user's conversations. Tapping one navigates to
/// [threadRoutePrefix]?roomId=... (each role registers its own thread route
/// so the shared role shell / bottom nav keeps showing).
class ChatListScreen extends ConsumerWidget {
  const ChatListScreen({super.key, required this.threadRoutePrefix});

  final String threadRoutePrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roomsAsync = ref.watch(myChatRoomsProvider);
    final currentUser = ref.watch(currentUserProvider);

    return roomsAsync.when(
      loading: () => const ShimmerList(padding: EdgeInsets.all(16)),
      error: (error, _) => EmptyState(
        icon: Icons.error_outline,
        title: 'Could not load conversations',
        message: '$error',
        isError: true,
      ),
      data: (rooms) {
        if (rooms.isEmpty) {
          return const EmptyState(
            icon: Icons.chat_bubble_outline,
            title: 'No conversations yet',
            message: 'Messages with teachers, parents and staff show up here.',
          );
        }
        final userId = currentUser?.id ?? '';
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: rooms.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final room = rooms[i];
            final title = room.displayTitle(userId);
            final isGroup = room.memberIds.length > 2;
            return GlassCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  child: Icon(
                    isGroup ? Icons.groups : Icons.person,
                    color: AppColors.primary,
                  ),
                ),
                title: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  room.lastMessage ?? 'Say hello 👋',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: room.lastMessageAt == null
                    ? null
                    : Text(
                        _relativeTime(room.lastMessageAt!),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                onTap: () => context.push(
                  '$threadRoutePrefix?roomId=${room.id}&title=${Uri.encodeComponent(title)}',
                ),
              ),
            );
          },
        );
      },
    );
  }

  static String _relativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    return DateFormat('d MMM').format(time);
  }
}

/// A single conversation thread: live messages + a composer.
class ChatThreadScreen extends ConsumerStatefulWidget {
  const ChatThreadScreen({super.key, required this.roomId, this.title});

  final String roomId;
  final String? title;

  @override
  ConsumerState<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends ConsumerState<ChatThreadScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await ref.read(sendChatMessageProvider)(widget.roomId, text);
      _controller.clear();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(roomMessagesProvider(widget.roomId));
    final currentUser = ref.watch(currentUserProvider);
    final userId = currentUser?.id ?? '';

    return Scaffold(
      appBar: widget.title == null
          ? null
          : AppBar(title: Text(widget.title!), automaticallyImplyLeading: true),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => EmptyState(
                icon: Icons.error_outline,
                title: 'Could not load messages',
                message: '$error',
                isError: true,
              ),
              data: (messages) {
                if (messages.isEmpty) {
                  return const EmptyState(
                    icon: Icons.chat_bubble_outline,
                    title: 'No messages yet',
                    message: 'Send the first message below.',
                  );
                }
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scrollController.hasClients) {
                    _scrollController.jumpTo(
                      _scrollController.position.maxScrollExtent,
                    );
                  }
                });
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, i) => _MessageBubble(
                    message: messages[i],
                    isMine: messages[i].senderId == userId,
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _send(),
                      textInputAction: TextInputAction.send,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.isMine});

  final ChatMessageEntity message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: GlassCard(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.75,
          ),
          child: Column(
            crossAxisAlignment: isMine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (!isMine)
                Text(
                  message.senderName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              const SizedBox(height: 4),
              Text(message.text),
              const SizedBox(height: 4),
              Text(
                DateFormat('h:mm a').format(message.sentAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
