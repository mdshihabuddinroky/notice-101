import 'package:flutter/material.dart';
import 'package:notice101/common/style/app_theme.dart';
import 'package:notice101/widgets/common/press.dart';

class ActionButton extends StatelessWidget {
  const ActionButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final m = context.metrics;
    return Press(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: m.hit, minWidth: m.hit * 2),
        padding: EdgeInsets.symmetric(horizontal: m.s24, vertical: m.s8),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: colors.action, borderRadius: BorderRadius.circular(m.radiusChip)),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.onAction, fontWeight: FontWeight.w700, fontSize: 15, height: 1.3),
        ),
      ),
    );
  }
}
