import 'package:notice101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice101/features/notices/presentation/providers/notice_events.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_providers.g.dart';

// the real one is injected in bootstrap, never imported here
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) => throw UnimplementedError('override in bootstrap');

@Riverpod(keepAlive: true)
NoticeEvents noticeEvents(Ref ref) {
  final events = NoticeEvents();
  ref.onDispose(events.dispose);
  return events;
}
