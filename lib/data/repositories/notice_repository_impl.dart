import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_connect/core/constants/app_constants.dart';
import 'package:edu_connect/core/constants/firestore_collections.dart';
import 'package:edu_connect/core/services/notification_service.dart';
import 'package:edu_connect/data/mock/mock_data.dart';
import 'package:edu_connect/data/models/notice_model.dart';
import 'package:edu_connect/domain/entities/notice_entity.dart';
import 'package:edu_connect/domain/repositories/notice_repository.dart';

/// Firestore-backed notice repository with demo-mode fallback.
class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({FirebaseFirestore? firestore, bool? useDemoMode})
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

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(FirestoreCollections.notices);

  @override
  Future<List<NoticeEntity>> getNotices({
    required String schoolId,
    NoticeType? type,
    bool includeExpired = false,
    int limit = 20,
  }) async {
    if (_useDemoMode) {
      var results = MockData.notices
          .where((n) => n.schoolId == schoolId)
          .toList();
      if (type != null) {
        results = results.where((n) => n.type == type).toList();
      }
      if (!includeExpired) {
        results = results.where((n) => !n.isExpired).toList();
      }
      results.sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.publishedAt.compareTo(a.publishedAt);
      });
      if (results.length > limit) {
        results = results.take(limit).toList();
      }
      return results;
    }

    Query<Map<String, dynamic>> query = _collection.where(
      'schoolId',
      isEqualTo: schoolId,
    );

    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }

    final snapshot = await query.orderBy('publishedAt', descending: true).get();
    var results = snapshot.docs.map(NoticeModel.fromFirestore).toList();

    if (!includeExpired) {
      results = results.where((n) => !n.isExpired).toList();
    }
    if (results.length > limit) {
      results = results.take(limit).toList();
    }
    return results;
  }

  @override
  Future<NoticeEntity?> getNoticeById(String noticeId) async {
    if (_useDemoMode) {
      try {
        return MockData.notices.firstWhere((n) => n.id == noticeId);
      } on StateError {
        return null;
      }
    }

    final doc = await _collection.doc(noticeId).get();
    if (!doc.exists) return null;
    return NoticeModel.fromFirestore(doc);
  }

  @override
  Future<NoticeEntity> createNotice(NoticeEntity notice) async {
    final NoticeEntity created;
    if (_useDemoMode) {
      final model = NoticeModel.fromEntity(notice);
      MockData.notices.add(model);
      created = model;
    } else {
      final model = NoticeModel.fromEntity(notice);
      final docRef = notice.id.isEmpty
          ? _collection.doc()
          : _collection.doc(notice.id);
      await docRef.set(model.toFirestore());
      final saved = await docRef.get();
      created = NoticeModel.fromFirestore(saved);
    }

    // Every new notice is also pushed as a notification — local in demo
    // mode, and (once a real Firebase project sends the FCM payload from
    // the server side) through the same channel in production.
    unawaited(
      NotificationService.instance.showLocal(
        title: 'New notice: ${created.title}',
        body: created.body,
      ),
    );

    return created;
  }

  @override
  Future<NoticeEntity> updateNotice(NoticeEntity notice) async {
    if (_useDemoMode) {
      final index = MockData.notices.indexWhere((n) => n.id == notice.id);
      if (index == -1) throw StateError('Notice not found: ${notice.id}');
      final model = NoticeModel.fromEntity(notice);
      MockData.notices[index] = model;
      return model;
    }

    final model = NoticeModel.fromEntity(notice);
    await _collection.doc(notice.id).update(model.toFirestore());
    final updated = await _collection.doc(notice.id).get();
    return NoticeModel.fromFirestore(updated);
  }

  @override
  Future<void> deleteNotice(String noticeId) async {
    if (_useDemoMode) {
      MockData.notices.removeWhere((n) => n.id == noticeId);
      return;
    }
    await _collection.doc(noticeId).delete();
  }

  @override
  Future<NoticeEntity> pinNotice({
    required String noticeId,
    required bool isPinned,
  }) async {
    final existing = await getNoticeById(noticeId);
    if (existing == null) {
      throw StateError('Notice not found: $noticeId');
    }
    return updateNotice(existing.copyWith(isPinned: isPinned));
  }
}
