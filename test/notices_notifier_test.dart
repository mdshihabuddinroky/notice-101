import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice101/features/notices/presentation/providers/notice_events.dart';
import 'package:notice101/features/notices/presentation/providers/notice_providers.dart';
import 'package:notice101/features/notices/presentation/providers/notices_notifier.dart';

import 'helpers/fakes.dart';

void main() {
  late FakeRepository repo;
  late ProviderContainer container;
  late List<NoticeEvent> events;

  Future<void> start(FakeRepository r) async {
    repo = r;
    container = ProviderContainer(overrides: [noticeRepositoryProvider.overrideWithValue(r)]);
    addTearDown(container.dispose);
    events = [];
    container.read(noticeEventsProvider).stream.listen(events.add);
    await container.read(noticesProvider.future);
  }

  Notices notifier() => container.read(noticesProvider.notifier);
  bool isRead(String id) => container.read(noticesProvider).requireValue.notices.firstWhere((n) => n.id == id).isRead;
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('marking read is optimistic and rolls back when the save fails', () async {
    await start(FakeRepository(feedOf([notice('a'), notice('b')]))..saveGate = Completer<void>());
    repo.failSave = true;

    final done = notifier().setRead('a', true);
    expect(isRead('a'), isTrue);
    expect(isRead('b'), isFalse);

    repo.saveGate!.complete();
    await done;
    expect(isRead('a'), isFalse);
    await settle();
    expect(events.single, isA<SaveFailed>());
  });

  test('retry from the failure event runs the same operation again', () async {
    await start(FakeRepository(feedOf([notice('a')]))..failSave = true);
    await notifier().setRead('a', true);
    await settle();

    repo.failSave = false;
    await (events.single as SaveFailed).retry();
    expect(isRead('a'), isTrue);
    expect(repo.saveCalls, 2);
  });

  test('mark all read rolls back every id it changed', () async {
    await start(FakeRepository(feedOf([notice('a'), notice('b'), notice('c', read: true)]))..failSave = true);

    await notifier().markAllRead();
    expect(isRead('a'), isFalse);
    expect(isRead('b'), isFalse);
    expect(isRead('c'), isTrue);
    await settle();
    expect(events.single, isA<SaveFailed>());
  });

  test('saves run one after another in tap order', () async {
    await start(FakeRepository(feedOf([notice('a'), notice('b')])));
    repo.saveGate = Completer<void>();

    final first = notifier().setRead('a', true);
    final second = notifier().setRead('b', true);
    await settle();
    expect(repo.saveCalls, 1);

    repo.saveGate!.complete();
    await Future.wait([first, second]);
    expect(repo.saveCalls, 2);
  });

  test('an undo during the save ends in the last requested state', () async {
    await start(FakeRepository(feedOf([notice('a')])));
    repo.saveGate = Completer<void>();

    final read = notifier().setRead('a', true);
    final undo = notifier().setRead('a', false);
    expect(isRead('a'), isFalse);

    repo.saveGate!.complete();
    await Future.wait([read, undo]);
    expect(repo.saveCalls, 2);
    expect(isRead('a'), isFalse);
    await settle();
    expect(events, isEmpty);
  });

  test('a failed save does not roll back an id that has a later save, and the chain goes on', () async {
    await start(FakeRepository(feedOf([notice('a')])));
    repo.saveGate = Completer<void>();
    repo.failSave = true;

    final read = notifier().setRead('a', true);
    final undo = notifier().setRead('a', false);
    repo.saveGate!.complete();
    await read;
    expect(isRead('a'), isFalse);

    repo.failSave = false;
    await undo;
    expect(isRead('a'), isFalse);
    await settle();
    expect(events, isEmpty);

    await notifier().setRead('a', true);
    expect(isRead('a'), isTrue);
  });

  test('mark all covers an id whose single save is still pending', () async {
    await start(FakeRepository(feedOf([notice('a'), notice('b')])));
    repo.saveGate = Completer<void>();

    final single = notifier().setRead('a', true);
    final all = notifier().markAllRead();
    expect(isRead('a'), isTrue);
    expect(isRead('b'), isTrue);

    repo.saveGate!.complete();
    await Future.wait([single, all]);
    expect(repo.saveCalls, 2);
    expect(isRead('a') && isRead('b'), isTrue);
    await settle();
    expect(events, isEmpty);
  });

  test('a failed mark all after a single save only rolls back what is left', () async {
    await start(FakeRepository(feedOf([notice('a'), notice('b')])));
    repo.saveGate = Completer<void>();

    final single = notifier().setRead('a', true);
    repo.failSave = true;
    final all = notifier().markAllRead();
    repo.saveGate!.complete();
    await Future.wait([single, all]);

    expect(isRead('a'), isFalse);
    expect(isRead('b'), isFalse);
    await settle();
    expect(events, hasLength(1));
  });

  test('tapping a notice twice makes one save', () async {
    await start(FakeRepository(feedOf([notice('a')]))..saveGate = Completer<void>());

    final first = notifier().setRead('a', true);
    await notifier().setRead('a', true);
    expect(repo.saveCalls, 1);

    repo.saveGate!.complete();
    await first;
  });

  test('opening an already read notice makes no save call', () async {
    await start(FakeRepository(feedOf([notice('a', read: true)])));
    await notifier().setRead('a', true);
    expect(repo.saveCalls, 0);
  });

  test('mark all twice at once saves once', () async {
    await start(FakeRepository(feedOf([notice('a')]))..saveGate = Completer<void>());
    final first = notifier().markAllRead();
    await notifier().markAllRead();
    expect(repo.saveCalls, 1);
    repo.saveGate!.complete();
    await first;
  });

  test('a refresh that finishes during a save does not overwrite the optimistic state', () async {
    await start(FakeRepository(feedOf([notice('a'), notice('b')])));
    repo.saveGate = Completer<void>();

    final save = notifier().setRead('a', true);
    // the refresh answer predates the save
    final refresh = notifier().refresh();
    await settle();
    expect(isRead('a'), isTrue);

    repo.saveGate!.complete();
    await Future.wait([save, refresh]);
    expect(isRead('a'), isTrue);
  });

  test('a refresh keeps the old list and tells the screen when it fails', () async {
    await start(FakeRepository(feedOf([notice('a')])));
    repo.failFetch = true;

    await notifier().refresh();
    final state = container.read(noticesProvider);
    expect(state.requireValue.notices, hasLength(1));
    await settle();
    expect(events.single, isA<RefreshFailed>());
  });

  test('a failed load is an error, reload goes back to loading and then data', () async {
    repo = FakeRepository(feedOf([notice('a')]))..failFetch = true;
    container = ProviderContainer(overrides: [noticeRepositoryProvider.overrideWithValue(repo)]);
    addTearDown(container.dispose);
    container.listen(noticesProvider, (_, _) {});
    await expectLater(container.read(noticesProvider.future), throwsA(anything));
    expect(container.read(noticesProvider).hasError, isTrue);

    repo.failFetch = false;
    repo.fetchGate = Completer<void>();
    final reload = notifier().reload();
    expect(container.read(noticesProvider).isLoading, isTrue);
    expect(container.read(noticesProvider).hasValue, isFalse);
    final calls = repo.fetchCalls;
    await notifier().reload();
    expect(repo.fetchCalls, calls);
    repo.fetchGate!.complete();
    await reload;
    expect(container.read(noticesProvider).requireValue.notices, hasLength(1));
  });

  test('a failed load is not retried automatically', () {
    fakeAsync((async) {
      repo = FakeRepository(feedOf([]))..failFetch = true;
      container = ProviderContainer(overrides: [noticeRepositoryProvider.overrideWithValue(repo)]);
      container.listen(noticesProvider, (_, _) {});
      async.elapse(const Duration(seconds: 30));
      expect(repo.fetchCalls, 1);
      expect(container.read(noticesProvider).hasError, isTrue);
      container.dispose();
    });
  });
}
