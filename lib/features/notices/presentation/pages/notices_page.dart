import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice101/common/l10n/l10n.dart';
import 'package:notice101/common/motion/app_haptics.dart';
import 'package:notice101/common/motion/life.dart';
import 'package:notice101/common/style/app_theme.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/providers/notice_events.dart';
import 'package:notice101/features/notices/presentation/providers/notice_providers.dart';
import 'package:notice101/features/notices/presentation/providers/notice_view.dart';
import 'package:notice101/features/notices/presentation/providers/notices_notifier.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice101/features/notices/presentation/widgets/notices_header.dart';
import 'package:notice101/features/notices/presentation/widgets/notices_skeleton.dart';
import 'package:notice101/features/notices/presentation/widgets/settings_sheet.dart';
import 'package:notice101/widgets/common/action_button.dart';
import 'package:notice101/widgets/common/state_panel.dart';

class NoticesPage extends ConsumerStatefulWidget {
  const NoticesPage({super.key});

  @override
  ConsumerState<NoticesPage> createState() => _NoticesPageState();
}

class _NoticesPageState extends ConsumerState<NoticesPage> {
  final _scroll = ScrollController();
  final _collapse = ValueNotifier<double>(0);
  StreamSubscription<NoticeEvent>? _events;

  static const _collapseDistance = 48.0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _events = ref.read(noticeEventsProvider).stream.listen(_onEvent);
  }

  @override
  void dispose() {
    _events?.cancel();
    _scroll.dispose();
    _collapse.dispose();
    super.dispose();
  }

  void _onScroll() {
    final offset = _scroll.hasClients ? _scroll.offset : 0.0;
    _collapse.value = (offset / _collapseDistance).clamp(0.0, 1.0);
  }

  void _onEvent(NoticeEvent event) {
    if (!mounted) return;
    AppHaptics.error();
    switch (event) {
      case SaveFailed():
        _snack(
          context.t(event.markingUnread ? 'snack.save_failed_unread' : 'snack.save_failed'),
          action: SnackBarAction(label: context.t('snack.retry'), onPressed: () => event.retry()),
        );
      case RefreshFailed():
        _snack(context.t(event.hadList ? 'snack.refresh_failed' : 'snack.load_failed'));
    }
  }

  // replaces the current one instead of queueing
  void _snack(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message), action: action, duration: const Duration(seconds: 5)));
  }

  void _onTap(Notice notice) {
    final opened = ref.read(noticeViewControllerProvider.notifier).toggleExpanded(notice.id);
    if (opened && !notice.isRead) ref.read(noticesProvider.notifier).setRead(notice.id, true);
  }

  void _onSwipe(Notice notice) {
    final notifier = ref.read(noticesProvider.notifier);
    final read = !notice.isRead;
    notifier.setRead(notice.id, read);
    if (read && ref.read(noticeViewControllerProvider).filter == NoticeFilter.unread) {
      ref.read(noticeViewControllerProvider.notifier).hold(notice.id);
    }
    AppHaptics.confirm();
    _snack(
      context.t(read ? 'snack.marked_read' : 'snack.marked_unread'),
      action: SnackBarAction(label: context.t('snack.undo'), onPressed: () => notifier.setRead(notice.id, !read)),
    );
  }

  void _onFilter(NoticeFilter filter) {
    AppHaptics.select();
    ref.read(noticeViewControllerProvider.notifier).setFilter(filter);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final m = context.metrics;
    final async = ref.watch(noticesProvider);
    final view = ref.watch(noticeViewControllerProvider);
    final unread = ref.watch(unreadCountProvider);
    final loading = async.isLoading && !async.hasValue;
    final showControls = async.hasValue && async.requireValue.notices.isNotEmpty;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (Theme.of(context).brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              NoticesHeader(
                collapse: _collapse,
                unread: unread,
                showControls: showControls,
                filter: view.filter,
                onFilter: _onFilter,
                onMarkAll: () {
                  AppHaptics.confirm();
                  ref.read(noticesProvider.notifier).markAllRead();
                },
                onSettings: () => showSettingsSheet(context),
              ),
              Expanded(
                child: Stack(
                  children: [
                    RefreshIndicator(
                      color: colors.action,
                      backgroundColor: colors.unreadCard,
                      onRefresh: ref.read(noticesProvider.notifier).refresh,
                      child: CustomScrollView(
                        controller: _scroll,
                        physics: loading ? const NeverScrollableScrollPhysics() : const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          if (loading)
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(m.gutter, m.s8, m.gutter, 0),
                              sliver: const SliverToBoxAdapter(child: NoticesSkeleton()),
                            )
                          else if (!async.hasValue)
                            SliverFillRemaining(hasScrollBody: false, child: _errorPanel())
                          else
                            ..._listSlivers(async.requireValue, view),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: m.s16,
                      child: IgnorePointer(
                        child: ValueListenableBuilder<double>(
                          valueListenable: _collapse,
                          builder: (context, t, _) => Opacity(
                            opacity: t,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [colors.background, colors.background.withValues(alpha: 0)],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _errorPanel() => StatePanel(
    icon: Icons.warning_amber_rounded,
    danger: true,
    title: context.t('error.title'),
    body: context.t('error.body'),
    action: IntrinsicWidth(
      child: ActionButton(label: context.t('error.retry'), onTap: ref.read(noticesProvider.notifier).reload),
    ),
  );

  List<Widget> _listSlivers(NoticeFeed feed, NoticeView view) {
    final m = context.metrics;
    final visible = ref.watch(visibleNoticesProvider);
    if (visible.isEmpty) {
      final panel = feed.notices.isEmpty
          ? StatePanel(icon: Icons.campaign_rounded, title: context.t('empty.title'), body: context.t('empty.body'))
          : switch (view.filter) {
              NoticeFilter.unread => StatePanel(
                icon: Icons.done_all_rounded,
                title: context.t('caught_up.title'),
                body: context.t('caught_up.body'),
              ),
              _ => StatePanel(
                icon: Icons.inbox_outlined,
                title: context.t('category_empty.title', args: {'category': context.t('category.${view.filter.name}')}),
                body: context.t('category_empty.body'),
              ),
            };
      return [SliverFillRemaining(hasScrollBody: false, child: panel)];
    }
    // room for a floating snackbar below the last card
    final bottom = MediaQuery.paddingOf(context).bottom + m.s48 * 2;
    return [
      Arrival(
        child: SliverPadding(
          padding: EdgeInsets.fromLTRB(m.gutter, m.s8, m.gutter, bottom),
          sliver: SliverList.builder(
            itemCount: visible.length,
            findChildIndexCallback: (key) {
              final index = visible.indexWhere((n) => key == ValueKey(n.id));
              return index < 0 ? null : index;
            },
            itemBuilder: (context, i) {
              final notice = visible[i];
              return Rise(
                key: ValueKey(notice.id),
                order: i,
                child: Padding(
                  padding: EdgeInsets.only(bottom: m.s12),
                  child: NoticeCard(
                    notice: notice,
                    now: feed.serverTime,
                    expanded: view.expanded.contains(notice.id),
                    onTap: () => _onTap(notice),
                    onToggleRead: () => _onSwipe(notice),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ];
  }
}
