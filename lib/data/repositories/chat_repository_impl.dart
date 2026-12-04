import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/chat_message_model.dart';
import 'package:edu_connect/data/models/chat_room_model.dart';
import 'package:edu_connect/data/models/user_model.dart'
    show ModelSerialization;
import 'package:edu_connect/domain/entities/chat_message_entity.dart';
import 'package:edu_connect/domain/entities/chat_room_entity.dart';
import 'package:edu_connect/domain/repositories/chat_repository.dart';

/// Firestore-backed chat repository with demo-mode fallback.
///
/// Demo mode keeps rooms/messages in [MockData] (shared, in-memory, reset on
/// app restart) and republishes the current snapshot on a broadcast stream
/// whenever anything changes, so every open chat screen updates live without
/// needing a real backend.
class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
    : _injectedFirestore = firestore,
      _useDemoMode = useDemoMode ?? AppConstants.useDemoMode;

  final FirebaseFirestore? _injectedFirestore;
  final bool _useDemoMode;

  // Resolved lazily (not in the constructor) so that merely
  // constructing this repository - which Riverpod does eagerly for
  // its provider, even while the app only ever runs in demo mode -
  // never touches Firebase. See FirebaseAuthRemoteDataSource for the
  // same fix applied to auth.
  FirebaseFirestore get _firestore => _injectedFirestore ?? FirebaseFirestore.instance;

  // Shared across every instance (repository Providers may be rebuilt), so
  // all open screens observe the same in-memory demo state.
  static final StreamController<void> _demoBus =
      StreamController<void>.broadcast();

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _firestore.collection(FirestoreCollections.chatRooms);

  CollectionReference<Map<String, dynamic>> _messagesOf(String roomId) =>
      _rooms.doc(roomId).collection(FirestoreCollections.messages);

  @override
  Stream<List<ChatRoomEntity>> watchRoomsForUser(String userId) {
    if (_useDemoMode) {
      Iterable<ChatRoomModel> snapshot() =>
          MockData.chatRooms.where((r) => r.memberIds.contains(userId)).toList()
            ..sort((a, b) {
              final aTime =
                  a.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
              final bTime =
                  b.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
              return bTime.compareTo(aTime);
            });

      return Stream<void>.multi((controller) {
        controller.add(null);
        final sub = _demoBus.stream.listen(controller.add);
        controller.onCancel = sub.cancel;
      }).map((_) => snapshot().toList());
    }

    return _rooms
        .where('memberIds', arrayContains: userId)
        .snapshots()
        .map((snap) => snap.docs.map(ChatRoomModel.fromFirestore).toList());
  }

  @override
  Stream<List<ChatMessageEntity>> watchMessages(String roomId) {
    if (_useDemoMode) {
      List<ChatMessageModel> snapshot() =>
          MockData.chatMessages.where((m) => m.roomId == roomId).toList()
            ..sort((a, b) => a.sentAt.compareTo(b.sentAt));

      return Stream<void>.multi((controller) {
        controller.add(null);
        final sub = _demoBus.stream.listen(controller.add);
        controller.onCancel = sub.cancel;
      }).map((_) => snapshot().toList());
    }

    return _messagesOf(roomId)
        .orderBy('sentAt')
        .snapshots()
        .map((snap) => snap.docs.map(ChatMessageModel.fromFirestore).toList());
  }

  @override
  Future<ChatRoomEntity> getOrCreateDirectRoom({
    required String schoolId,
    required String userAId,
    required String userAName,
    required String userBId,
    required String userBName,
  }) async {
    if (_useDemoMode) {
      try {
        return MockData.chatRooms.firstWhere(
          (r) =>
              r.memberIds.length == 2 &&
              r.memberIds.contains(userAId) &&
              r.memberIds.contains(userBId),
        );
      } on StateError {
        final room = ChatRoomModel(
          id: 'room_${MockData.chatRooms.length + 1}',
          schoolId: schoolId,
          memberIds: [userAId, userBId],
          memberNames: {userAId: userAName, userBId: userBName},
        );
        MockData.chatRooms.add(room);
        _demoBus.add(null);
        return room;
      }
    }

    final existing = await _rooms
        .where('memberIds', arrayContains: userAId)
        .get();
    for (final doc in existing.docs) {
      final memberIds = List<String>.from(
        (doc.data()['memberIds'] as List<dynamic>? ?? []),
      );
      if (memberIds.length == 2 && memberIds.contains(userBId)) {
        return ChatRoomModel.fromFirestore(doc);
      }
    }

    final model = ChatRoomModel(
      id: '',
      schoolId: schoolId,
      memberIds: [userAId, userBId],
      memberNames: {userAId: userAName, userBId: userBName},
    );
    final docRef = _rooms.doc();
    await docRef.set(model.toFirestore());
    final created = await docRef.get();
    return ChatRoomModel.fromFirestore(created);
  }

  @override
  Future<ChatMessageEntity> sendMessage({
    required String roomId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Message text cannot be empty');
    }

    if (_useDemoMode) {
      final message = ChatMessageModel(
        id: 'msg_${MockData.chatMessages.length + 1}',
        roomId: roomId,
        senderId: senderId,
        senderName: senderName,
        text: trimmed,
        sentAt: DateTime.now(),
      );
      MockData.chatMessages.add(message);

      final index = MockData.chatRooms.indexWhere((r) => r.id == roomId);
      if (index != -1) {
        MockData.chatRooms[index] = ChatRoomModel.fromEntity(
          MockData.chatRooms[index].copyWith(
            lastMessage: trimmed,
            lastMessageAt: message.sentAt,
            lastSenderId: senderId,
          ),
        );
      }
      _demoBus.add(null);
      return message;
    }

    final model = ChatMessageModel(
      id: '',
      roomId: roomId,
      senderId: senderId,
      senderName: senderName,
      text: trimmed,
      sentAt: DateTime.now(),
    );
    final docRef = _messagesOf(roomId).doc();
    await docRef.set(model.toFirestore());
    await _rooms.doc(roomId).update({
      'lastMessage': trimmed,
      'lastMessageAt': ModelSerialization.toFirestoreDateTime(model.sentAt),
      'lastSenderId': senderId,
    });
    final saved = await docRef.get();
    return ChatMessageModel.fromFirestore(saved);
  }
}
