import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:notice101/common/l10n/l10n.dart';
import 'package:notice101/common/motion/life.dart';
import 'package:notice101/common/style/app_theme.dart';
import 'package:notice101/features/notices/presentation/providers/notice_view.dart';
import 'package:notice101/widgets/common/app_chip.dart';
import 'package:notice101/widgets/common/glass_circle_button.dart';
import 'package:notice101/widgets/common/press.dart';

class NoticesHeader extends StatelessWidget {
  const NoticesHeader({
    super.key,
    required this.collapse,
    required this.unread,
    required this.showControls,
    required this.filter,
    required this.onFilter,
    required this.onMarkAll,
    required this.onSettings,
  });

  final ValueListenable<double> collapse;
  final int unread;

  // chips and mark all only make sense once there is a list
  final bool showControls;
  final NoticeFilter filter;
  final ValueChanged<NoticeFilter> onFilter;
  final VoidCallback onMarkAll;
  final VoidCallback onSettings;

  static const _bigTitle = 32.0;
  static const _smallTitle = 21.0;

  @override
  Widget build(BuildContext context) {
    final m = context.metrics;
    return Padding(
      padding: EdgeInsets.fromLTRB(m.gutter, m.s8, m.gutter, m.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                Expanded(
                  child: _Title(collapse: collapse, unread: unread),
                ),
                if (showControls && unread > 0)
                  // capped so the title keeps the rest of the row
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * 0.38),
                    child: Press(
                      onTap: onMarkAll,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: m.s8),
                        child: Text(
                          context.t('header.mark_all'),
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: context.colors.action,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ),
                  ),
                GlassCircleButton(
                  icon: Icons.tune_rounded,
                  symbol: 'slider.horizontal.3',
                  label: context.t('header.settings'),
                  onTap: onSettings,
                ),
              ],
            ),
          ),
          if (showControls) ...[
            SizedBox(height: m.s4),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              // let chips scroll to the screen edge
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  for (final f in NoticeFilter.values) ...[
                    AppChip(
                      label: switch (f) {
                        NoticeFilter.all => context.t('filter.all'),
                        NoticeFilter.unread => context.t('filter.unread'),
                        _ => context.t('category.${f.name}'),
                      },
                      selected: f == filter,
                      onTap: () => onFilter(f),
                    ),
                    if (f != NoticeFilter.values.last) SizedBox(width: m.s8),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.collapse, required this.unread});

  final ValueListenable<double> collapse;
  final int unread;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final m = context.metrics;
    final count = context.digits(unread);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: ValueListenableBuilder<double>(
          valueListenable: collapse,
          builder: (context, t, child) => Transform.scale(
            scale: 1 - t * (1 - NoticesHeader._smallTitle / NoticesHeader._bigTitle),
            alignment: AlignmentDirectional.centerStart,
            child: child,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  context.t('app.title'),
                  maxLines: 1,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontSize: NoticesHeader._bigTitle,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                    // tight tracking would break Bangla letters
                    letterSpacing: Localizations.localeOf(context).languageCode == 'en' ? -0.6 : 0,
                    color: colors.ink,
                  ),
                ),
              ),
              if (unread > 0)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: m.s8),
                  child: Semantics(
                    label: context.t('header.unread_count', args: {'count': count}),
                    excludeSemantics: true,
                    child: Container(
                      constraints: BoxConstraints(minWidth: m.s24, minHeight: m.s24),
                      padding: EdgeInsets.symmetric(horizontal: m.s8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: colors.action, borderRadius: BorderRadius.circular(m.s12)),
                      child: Roll(
                        count,
                        value: unread,
                        style: TextStyle(
                          color: colors.onAction,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
