import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/app/config/network/debug_faults.dart';
import 'package:notice101/features/notices/data/api/mock_notice_adapter.dart';
import 'package:notice101/features/notices/data/api/notice_api.dart';
import 'package:notice101/features/notices/data/local/read_state_store.dart';
import 'package:notice101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice101/features/notices/domain/entities/failure.dart';
import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

class _FailingStore extends ReadStateStore {
  const _FailingStore(super.prefs);

  @override
  Future<bool> save(Map<String, bool> flags) async => false;
}

void main() {
  late SharedPreferences prefs;
  late DebugFaults faults;
  late FakeReachability reachability;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    faults = DebugFaults();
    reachability = FakeReachability();
  });

  NoticeRepository build({Duration get = Duration.zero, Duration save = Duration.zero, ReadStateStore? store}) {
    final dio = Dio(BaseOptions(baseUrl: 'https://notices.mock'))
      ..httpClientAdapter = MockNoticeAdapter(
        loadSeed: () async => seedJson,
        store: store ?? ReadStateStore(prefs),
        reachability: reachability,
        faults: faults,
        now: () => serverNow,
        getDelay: get,
        saveDelay: save,
      );
    return NoticeRepositoryImpl(NoticeApi(dio));
  }

  test('returns the seed newest first, shifted so the newest is 2 hours old', () async {
    final feed = await build().fetchNotices();
    expect(feed.notices.map((n) => n.id), ['a', 'b', 'c']);
    expect(feed.serverTime.toUtc(), serverNow.toUtc());
    expect(serverNow.difference(feed.notices.first.publishedAt), const Duration(hours: 2));
  });

  test('the unread filter returns only unread notices', () async {
    final feed = await build().fetchNotices(unreadOnly: true);
    expect(feed.notices.map((n) => n.id), ['a', 'c']);
  });

  test('read state changes in both directions and shows on the next GET', () async {
    final repo = build();
    await repo.markRead('a');
    await repo.markUnread('b');
    final feed = await repo.fetchNotices();
    expect({for (final n in feed.notices) n.id: n.isRead}, {'a': true, 'b': false, 'c': false});

    expect(await repo.markAllRead(), 2);
    expect((await repo.fetchNotices()).notices.every((n) => n.isRead), isTrue);
  });

  test('read state survives a restart', () async {
    final first = build();
    await first.markRead('a');
    await first.markUnread('b');

    final afterRestart = await build().fetchNotices();
    expect({for (final n in afterRestart.notices) n.id: n.isRead}, {'a': true, 'b': false, 'c': false});
  });

  test('a failed save is not stored', () async {
    final repo = build();
    faults.failNextSave.value = true;
    await expectLater(repo.markRead('a'), throwsA(isA<ServerFailure>()));

    final afterRestart = await build().fetchNotices();
    expect(afterRestart.notices.firstWhere((n) => n.id == 'a').isRead, isFalse);
  });

  test('a save the device storage refuses fails and changes nothing in memory', () async {
    final repo = build(store: _FailingStore(prefs));
    await expectLater(repo.markRead('a'), throwsA(isA<ServerFailure>()));
    await expectLater(repo.markAllRead(), throwsA(isA<ServerFailure>()));
    final feed = await repo.fetchNotices();
    expect({for (final n in feed.notices) n.id: n.isRead}, {'a': false, 'b': true, 'c': false});
  });

  test('garbage in storage is ignored instead of crashing the load', () async {
    SharedPreferences.setMockInitialValues({'notice_read_flags': '{"a": "yes", "b": false, "c": 3}'});
    prefs = await SharedPreferences.getInstance();
    final feed = await build().fetchNotices();
    expect({for (final n in feed.notices) n.id: n.isRead}, {'a': false, 'b': false, 'c': false});

    SharedPreferences.setMockInitialValues({'notice_read_flags': '[1, 2'});
    prefs = await SharedPreferences.getInstance();
    expect((await build().fetchNotices()).notices, hasLength(3));
  });

  test('fail next load fires exactly once and turns itself off', () async {
    final repo = build();
    faults.failNextLoad.value = true;

    await expectLater(repo.fetchNotices(), throwsA(isA<ServerFailure>()));
    expect(faults.failNextLoad.value, isFalse);
    expect((await repo.fetchNotices()).notices, hasLength(3));
  });

  test('fail next save fires exactly once and leaves loads alone', () async {
    final repo = build();
    faults.failNextSave.value = true;

    expect((await repo.fetchNotices()).notices, hasLength(3));
    expect(faults.failNextSave.value, isTrue);
    await expectLater(repo.markRead('a'), throwsA(isA<ServerFailure>()));
    expect(faults.failNextSave.value, isFalse);
    await repo.markRead('a');
  });

  test('offline is a network failure and does not use up a debug switch', () async {
    final repo = build();
    reachability.online = false;
    faults.failNextLoad.value = true;

    await expectLater(repo.fetchNotices(), throwsA(isA<NetworkFailure>()));
    await expectLater(repo.markRead('a'), throwsA(isA<NetworkFailure>()));
    expect(faults.failNextLoad.value, isTrue);
  });

  test('the load takes 5 seconds in total, the reachability check included', () {
    fakeAsync((async) {
      reachability = FakeReachability(takes: const Duration(seconds: 2));
      final repo = build(get: const Duration(seconds: 5));
      var done = false;
      repo.fetchNotices().then((_) => done = true);

      async.elapse(const Duration(milliseconds: 4900));
      expect(done, isFalse);
      async.elapse(const Duration(milliseconds: 200));
      expect(done, isTrue);
    });
  });

  test('saves take half a second', () {
    fakeAsync((async) {
      final repo = build(save: const Duration(milliseconds: 500));
      var done = false;
      repo.markRead('a').then((_) => done = true);

      async.elapse(const Duration(milliseconds: 400));
      expect(done, isFalse);
      async.elapse(const Duration(milliseconds: 200));
      expect(done, isTrue);
    });
  });
}
