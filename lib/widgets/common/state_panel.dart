import 'package:flutter/material.dart';
import 'package:notice101/common/style/app_theme.dart';

class StatePanel extends StatelessWidget {
  const StatePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final m = context.metrics;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: m.gutter * 1.5, vertical: m.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: danger ? colors.dangerTint : colors.tint, shape: BoxShape.circle),
              child: Icon(icon, size: 34, color: danger ? colors.danger : colors.action),
            ),
            SizedBox(height: m.s16),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.35),
              ),
            ),
            SizedBox(height: m.s4),
            Text(
              body,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.mutedInk, height: 1.45),
            ),
            if (action != null) ...[SizedBox(height: m.s16), action!],
          ],
        ),
      ),
    );
  }
}
