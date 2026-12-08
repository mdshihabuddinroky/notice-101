import 'package:flutter/material.dart';
import 'package:notice101/common/style/app_theme.dart';
import 'package:notice101/widgets/common/press.dart';

class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final m = context.metrics;
    return IntrinsicWidth(
      child: Press(
        selected: selected,
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: m.s24 + m.s12),
          padding: EdgeInsets.symmetric(horizontal: m.s16, vertical: m.s8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? colors.action : Colors.transparent,
            borderRadius: BorderRadius.circular(m.radiusChip),
            border: Border.all(color: selected ? colors.action : colors.outline, width: 1.5),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? colors.onAction : colors.ink,
              fontWeight: FontWeight.w600,
              fontSize: 14,
              height: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}
