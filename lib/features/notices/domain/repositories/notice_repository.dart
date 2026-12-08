import 'package:notice101/features/notices/domain/entities/notice.dart';

abstract interface class NoticeRepository {
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false});
  Future<void> markRead(String id);
  Future<void> markUnread(String id);
  Future<int> markAllRead();
}
