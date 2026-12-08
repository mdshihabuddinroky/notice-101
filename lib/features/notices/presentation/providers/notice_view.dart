import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/providers/notices_notifier.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_view.freezed.dart';
part 'notice_view.g.dart';

enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  NoticeCategory? get category => switch (this) {
    NoticeFilter.exams => NoticeCategory.exams,
    NoticeFilter.classes => NoticeCategory.classes,
    NoticeFilter.general => NoticeCategory.general,
    _ => null,
  };
}

@freezed
abstract class NoticeView with _$NoticeView {
  const factory NoticeView({
    @Default(NoticeFilter.all) NoticeFilter filter,
    @Default(<String>{}) Set<String> expanded,
    // swiped in the Unread filter, kept until the filter changes
    @Default(<String>{}) Set<String> held,
  }) = _NoticeView;
}

@riverpod
class NoticeViewController extends _$NoticeViewController {
  @override
  NoticeView build() => const NoticeView();

  void setFilter(NoticeFilter filter) {
    if (filter == state.filter) return;
    state = NoticeView(filter: filter);
  }

  bool toggleExpanded(String id) {
    final open = !state.expanded.contains(id);
    state = state.copyWith(expanded: open ? {...state.expanded, id} : ({...state.expanded}..remove(id)));
    return open;
  }

  void hold(String id) => state = state.copyWith(held: {...state.held, id});
}

@riverpod
List<Notice> visibleNotices(Ref ref) {
  final notices = ref.watch(noticesProvider).value?.notices ?? const <Notice>[];
  final view = ref.watch(noticeViewControllerProvider);
  return [
    for (final n in notices)
      if (switch (view.filter) {
        NoticeFilter.all => true,
        // a just-opened notice stays until it is collapsed
        NoticeFilter.unread => !n.isRead || view.expanded.contains(n.id) || view.held.contains(n.id),
        _ => n.category == view.filter.category,
      })
        n,
  ];
}

@riverpod
int unreadCount(Ref ref) =>
    (ref.watch(noticesProvider).value?.notices ?? const <Notice>[]).where((n) => !n.isRead).length;
