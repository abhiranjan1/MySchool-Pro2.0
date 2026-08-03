import 'package:edu_connect/domain/entities/notice_entity.dart';

/// Contract for school notices and announcements.
abstract class NoticeRepository {
  Future<List<NoticeEntity>> getNotices({
    required String schoolId,
    NoticeType? type,
    bool includeExpired = false,
    int limit = 20,
  });

  Future<NoticeEntity?> getNoticeById(String noticeId);

  Future<NoticeEntity> createNotice(NoticeEntity notice);

  Future<NoticeEntity> updateNotice(NoticeEntity notice);

  Future<void> deleteNotice(String noticeId);

  Future<NoticeEntity> pinNotice({
    required String noticeId,
    required bool isPinned,
  });
}
