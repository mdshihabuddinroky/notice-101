import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/providers/notice_events.dart';
import 'package:notice101/features/notices/presentation/providers/notice_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_notifier.g.dart';

// no automatic retry, or the error state flickers
Duration? noRetry(int retryCount, Object error) => null;

@Riverpod(keepAlive: true, retry: noRetry)
class Notices extends _$Notices {
  // the last flag the server acknowledged for each id
  final _confirmed = <String, bool>{};
  // saves queued or running per id
  final _pending = <String, int>{};
  // saves run one after another, so the server sees them in tap order
  Future<void> _queue = Future.value();
  Set<String>? _touchedDuringRefresh;
  bool _refreshing = false;

  @override
  Future<NoticeFeed> build() async => _remember(await ref.read(noticeRepositoryProvider).fetchNotices());

  Future<void> reload() async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () async => _remember(await ref.read(noticeRepositoryProvider).fetchNotices()),
    );
    if (!ref.mounted) return;
    state = result;
  }

  Future<void> refresh() async {
    if (_refreshing || state.isLoading) return;
    _refreshing = true;
    _touchedDuringRefresh = {};
    try {
      final fresh = await ref.read(noticeRepositoryProvider).fetchNotices();
      if (!ref.mounted) return;
      state = AsyncData(_merge(fresh));
    } on Object {
      if (!ref.mounted) return;
      ref.read(noticeEventsProvider).add(RefreshFailed(hadList: state.hasValue));
    } finally {
      _refreshing = false;
      _touchedDuringRefresh = null;
    }
  }

  /// A request for the flag it already has is ignored, which is also the double-tap guard.
  Future<void> setRead(String id, bool read) {
    final notices = state.value?.notices ?? const <Notice>[];
    final index = notices.indexWhere((n) => n.id == id);
    if (index < 0 || notices[index].isRead == read) return Future.value();
    _apply({id: read});
    final repo = ref.read(noticeRepositoryProvider);
    return _save(
      ids: [id],
      read: read,
      call: () => read ? repo.markRead(id) : repo.markUnread(id),
      retry: () => setRead(id, read),
    );
  }

  Future<void> markAllRead() {
    final notices = state.value?.notices ?? const <Notice>[];
    if (notices.every((n) => n.isRead)) return Future.value();
    _apply({for (final n in notices) n.id: true});
    return _save(
      ids: [for (final n in notices) n.id],
      read: true,
      call: ref.read(noticeRepositoryProvider).markAllRead,
      retry: markAllRead,
    );
  }

  Future<void> _save({
    required List<String> ids,
    required bool read,
    required Future<void> Function() call,
    required Future<void> Function() retry,
  }) {
    for (final id in ids) {
      _pending[id] = (_pending[id] ?? 0) + 1;
      _touchedDuringRefresh?.add(id);
    }
    return _enqueue(() async {
      var failed = false;
      try {
        await call();
      } on Object {
        failed = true;
      }
      if (!ref.mounted) return;
      final rollback = <String, bool>{};
      for (final id in ids) {
        if (!failed) {
          _confirmed[id] = read;
        } else if (_pending[id] == 1) {
          // no later save for this id, so go back to what the server has
          rollback[id] = _confirmed[id] ?? !read;
        }
        final left = (_pending[id] ?? 1) - 1;
        if (left <= 0) {
          _pending.remove(id);
        } else {
          _pending[id] = left;
        }
      }
      final local = {for (final n in state.value?.notices ?? const <Notice>[]) n.id: n.isRead};
      rollback.removeWhere((id, flag) => local[id] == flag);
      if (rollback.isEmpty) return;
      _apply(rollback);
      ref.read(noticeEventsProvider).add(SaveFailed(retry: retry, markingUnread: ids.length == 1 && !read));
    });
  }

  Future<void> _enqueue(Future<void> Function() job) {
    final run = _queue.then((_) => job());
    // a failed job must not break the chain
    _queue = run.catchError((Object _) {});
    return run;
  }

  NoticeFeed _remember(NoticeFeed feed) {
    for (final n in feed.notices) {
      _confirmed[n.id] = n.isRead;
    }
    return feed;
  }

  void _apply(Map<String, bool> flags) {
    final feed = state.value;
    if (feed == null || flags.isEmpty) return;
    state = AsyncData(
      feed.copyWith(
        notices: [for (final n in feed.notices) flags.containsKey(n.id) ? n.copyWith(isRead: flags[n.id]!) : n],
      ),
    );
  }

  // a notice with a save pending, or touched while the fetch ran, keeps its local flag
  NoticeFeed _merge(NoticeFeed fresh) {
    final local = {for (final n in state.value?.notices ?? const <Notice>[]) n.id: n.isRead};
    final notices = <Notice>[];
    for (final n in fresh.notices) {
      final mine = local[n.id];
      if (mine != null && ((_pending[n.id] ?? 0) > 0 || _touchedDuringRefresh!.contains(n.id))) {
        notices.add(n.copyWith(isRead: mine));
      } else {
        _confirmed[n.id] = n.isRead;
        notices.add(n);
      }
    }
    return fresh.copyWith(notices: notices);
  }
}
