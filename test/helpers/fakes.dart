import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:notice101/app/config/network/reachability.dart';
import 'package:notice101/features/notices/domain/entities/failure.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';

final serverNow = DateTime(2026, 12, 8, 12);

Notice notice(
  String id, {
  bool read = false,
  NoticeCategory category = NoticeCategory.general,
  int hoursAgo = 1,
  String? link,
}) => Notice(
  id: id,
  category: category,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body of $id',
  bodyBn: 'আজকের বিজ্ঞপ্তির বিস্তারিত বিবরণ $id',
  publishedAt: serverNow.subtract(Duration(hours: hoursAgo)),
  isRead: read,
  link: link,
);

NoticeFeed feedOf(List<Notice> notices) => NoticeFeed(serverTime: serverNow, notices: notices);

class FakeRepository implements NoticeRepository {
  FakeRepository(this.feed);

  NoticeFeed feed;
  bool failFetch = false;
  bool failSave = false;
  Completer<void>? saveGate;
  Completer<void>? fetchGate;
  int fetchCalls = 0;
  int saveCalls = 0;

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) async {
    fetchCalls++;
    await fetchGate?.future;
    if (failFetch) throw const NetworkFailure();
    return feed;
  }

  Future<void> _save() async {
    saveCalls++;
    await saveGate?.future;
    if (failSave) throw const NetworkFailure();
  }

  @override
  Future<void> markRead(String id) => _save();

  @override
  Future<void> markUnread(String id) => _save();

  @override
  Future<int> markAllRead() async {
    await _save();
    return 0;
  }
}

class FakeReachability implements Reachability {
  FakeReachability({this.online = true, this.takes = Duration.zero});

  bool online;
  final Duration takes;

  @override
  Future<bool> isOnline() async {
    if (takes > Duration.zero) await Future<void>.delayed(takes);
    return online;
  }
}

class FileAssetLoader extends AssetLoader {
  const FileAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async =>
      jsonDecode(File('$path/${locale.languageCode}.json').readAsStringSync()) as Map<String, dynamic>;
}

const seedJson = '''
{"notices": [
  {"id": "a", "category": "exams", "title_en": "A", "title_bn": "ক", "body_en": "a", "body_bn": "ক", "published_at": "2026-12-08T09:00:00", "is_read": false},
  {"id": "b", "category": "classes", "title_en": "B", "title_bn": "খ", "body_en": "b", "body_bn": "খ", "published_at": "2026-12-07T09:00:00", "is_read": true},
  {"id": "c", "category": "general", "title_en": "C", "title_bn": "গ", "body_en": "c", "body_bn": "গ", "published_at": "2026-12-01T09:00:00", "is_read": false}
]}''';
