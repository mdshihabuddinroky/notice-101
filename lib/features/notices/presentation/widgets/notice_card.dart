import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:notice101/common/l10n/l10n.dart';
import 'package:notice101/common/motion/life.dart';
import 'package:notice101/common/motion/snap.dart';
import 'package:notice101/common/style/app_theme.dart';
import 'package:notice101/features/notices/domain/entities/notice.dart';
import 'package:notice101/features/notices/presentation/widgets/notice_text.dart';
import 'package:notice101/widgets/common/press.dart';

IconData categoryIcon(NoticeCategory category) => switch (category) {
  NoticeCategory.exams => Icons.assignment_outlined,
  NoticeCategory.classes => Icons.videocam_outlined,
  NoticeCategory.general => Icons.description_outlined,
};

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.now,
    required this.expanded,
    required this.onTap,
    required this.onToggleRead,
  });

  final Notice notice;
  final DateTime now;
  final bool expanded;
  final VoidCallback onTap;

  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final m = context.metrics;
    final read = notice.isRead;
    final toggleLabel = context.t(read ? 'notice.mark_unread' : 'notice.mark_read');
    final radius = BorderRadius.circular(m.radiusCard);
    return Dismissible(
      key: ValueKey('swipe-${notice.id}'),
      dismissThresholds: const {DismissDirection.startToEnd: 0.3, DismissDirection.endToStart: 0.3},
      // never dismisses: the swipe flips the flag and the card springs back
      confirmDismiss: (_) async {
        onToggleRead();
        return false;
      },
      background: _SwipeBackground(label: toggleLabel, alignment: AlignmentDirectional.centerStart, read: read),
      secondaryBackground: _SwipeBackground(label: toggleLabel, alignment: AlignmentDirectional.centerEnd, read: read),
      child: Semantics(
        container: true,
        expanded: expanded,
        value: context.t(read ? 'notice.state_read' : 'notice.state_unread'),
        customSemanticsActions: {CustomSemanticsAction(label: toggleLabel): onToggleRead},
        child: Press(
          padToHit: false,
          dip: 0.98,
          onTap: onTap,
          child: AnimatedContainer(
            duration: Snap.still(context) ? Duration.zero : Snap.settle,
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: read ? colors.readCard : colors.unreadCard,
              borderRadius: radius,
              border: Border.all(color: read ? colors.readCard : colors.unreadBorder, width: 1.2),
            ),
            padding: EdgeInsets.all(m.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(notice: notice, now: now),
                _Expandable(
                  expanded: expanded,
                  child: _Details(notice: notice, onToggleRead: onToggleRead),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.notice, required this.now});

  final Notice notice;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    final read = notice.isRead;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: m.hit,
          height: m.hit,
          decoration: BoxDecoration(
            color: read ? colors.skeleton : colors.tint,
            borderRadius: BorderRadius.circular(m.radiusTile),
          ),
          child: Icon(categoryIcon(notice.category), size: 22, color: read ? colors.readMuted : colors.action),
        ),
        SizedBox(width: m.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notice.title(context),
                style: text.titleSmall?.copyWith(
                  fontSize: 16,
                  height: 1.35,
                  fontWeight: read ? FontWeight.w500 : FontWeight.w700,
                  color: read ? colors.readInk : colors.ink,
                ),
              ),
              SizedBox(height: m.s4),
              Text(
                '${relativeTime(context, notice.publishedAt, now)} · ${notice.categoryLabel(context)}',
                style: text.bodySmall?.copyWith(
                  fontSize: 13,
                  height: 1.4,
                  color: read ? colors.readMuted : colors.mutedInk,
                ),
              ),
            ],
          ),
        ),
        Pop(
          trigger: read,
          child: read
              ? const SizedBox.shrink()
              : Padding(
                  padding: EdgeInsetsDirectional.only(start: m.s8, top: m.s4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: colors.brand, shape: BoxShape.circle),
                      ),
                      SizedBox(width: m.s4),
                      Text(
                        context.t('notice.new'),
                        style: TextStyle(color: colors.action, fontWeight: FontWeight.w700, fontSize: 13, height: 1.3),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.notice, required this.onToggleRead});

  final Notice notice;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final m = context.metrics;
    final name = notice.attachmentName;
    return Padding(
      padding: EdgeInsets.only(top: m.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notice.body(context),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontSize: 15, height: 1.55, color: notice.isRead ? colors.readInk : colors.ink),
          ),
          if (notice.link != null) ...[
            SizedBox(height: m.s12),
            Container(
              padding: EdgeInsets.symmetric(horizontal: m.s12, vertical: m.s8),
              decoration: BoxDecoration(color: colors.tint, borderRadius: BorderRadius.circular(m.radiusChip)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.attach_file_rounded, size: 18, color: colors.action),
                  SizedBox(width: m.s4),
                  Flexible(
                    child: Text(
                      name == null ? context.t('notice.attachment') : '${context.t('notice.attachment')} · $name',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.action, fontWeight: FontWeight.w700, fontSize: 13, height: 1.3),
                    ),
                  ),
                ],
              ),
            ),
          ],
          Press(
            onTap: onToggleRead,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: m.s8),
              child: Text(
                context.t(notice.isRead ? 'notice.mark_unread' : 'notice.mark_read'),
                style: TextStyle(color: colors.action, fontWeight: FontWeight.w700, fontSize: 14, height: 1.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.label, required this.alignment, required this.read});

  final String label;
  final AlignmentGeometry alignment;
  final bool read;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final m = context.metrics;
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: m.s24),
      decoration: BoxDecoration(color: colors.tint, borderRadius: BorderRadius.circular(m.radiusCard)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(read ? Icons.mark_email_unread_outlined : Icons.done_all_rounded, color: colors.action),
          SizedBox(width: m.s8),
          Flexible(
            child: Text(
              label,
              style: TextStyle(color: colors.action, fontWeight: FontWeight.w700, fontSize: 13, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

class _Expandable extends StatefulWidget {
  const _Expandable({required this.expanded, required this.child});

  final bool expanded;
  final Widget child;

  @override
  State<_Expandable> createState() => _ExpandableState();
}

class _ExpandableState extends State<_Expandable> {
  // the content stays while it collapses, and goes once the animation ends
  late bool _mounted = widget.expanded;

  @override
  void didUpdateWidget(_Expandable old) {
    super.didUpdateWidget(old);
    if (widget.expanded) _mounted = true;
  }

  @override
  Widget build(BuildContext context) {
    // AnimatedSize with zero duration trips layout asserts
    if (Snap.still(context)) {
      return SizedBox(width: double.infinity, child: widget.expanded ? widget.child : null);
    }
    return AnimatedSize(
      duration: Snap.settle,
      curve: Snap.curve,
      alignment: Alignment.topCenter,
      onEnd: () {
        if (!widget.expanded && _mounted) setState(() => _mounted = false);
      },
      child: ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: widget.expanded ? 1 : 0,
          child: SizedBox(width: double.infinity, child: _mounted ? widget.child : null),
        ),
      ),
    );
  }
}
