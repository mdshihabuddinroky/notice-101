import 'dart:async';

sealed class NoticeEvent {
  const NoticeEvent();
}

final class SaveFailed extends NoticeEvent {
  const SaveFailed({required this.retry, this.markingUnread = false});

  final Future<void> Function() retry;
  final bool markingUnread;
}

final class RefreshFailed extends NoticeEvent {
  const RefreshFailed({required this.hadList});

  final bool hadList;
}

class NoticeEvents {
  final _controller = StreamController<NoticeEvent>.broadcast();

  Stream<NoticeEvent> get stream => _controller.stream;

  void add(NoticeEvent event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  void dispose() => _controller.close();
}
