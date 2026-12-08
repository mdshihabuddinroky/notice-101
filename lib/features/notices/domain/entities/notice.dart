import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory { exams, classes, general }

@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _Notice;
}

@freezed
abstract class NoticeFeed with _$NoticeFeed {
  const factory NoticeFeed({required DateTime serverTime, required List<Notice> notices}) = _NoticeFeed;
}
