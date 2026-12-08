import 'package:flutter/material.dart';
import 'package:notice101/common/motion/app_haptics.dart';
import 'package:notice101/common/motion/snap.dart';
import 'package:notice101/common/style/app_theme.dart';

class Press extends StatefulWidget {
  const Press({
    super.key,
    required this.child,
    this.onTap,
    this.dip = 0.97,
    this.padToHit = true,
    this.semanticLabel,
    this.selected,
    this.excludeSemantics = false,
  });

  final Widget child;

  final VoidCallback? onTap;
  final double dip;

  final bool padToHit;
  final String? semanticLabel;
  final bool? selected;
  final bool excludeSemantics;

  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: Snap.fast,
    reverseDuration: Snap.settle,
  )..addStatusListener(_onStatus);
  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: Snap.dip, reverseCurve: Snap.curve.flipped);
  bool _held = false;

  // a quick tap still dips fully
  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && !_held) _c.reverse();
  }

  void _down(TapDownDetails _) {
    _held = true;
    if (!Snap.still(context)) _c.forward();
  }

  void _release() {
    _held = false;
    if (_c.isCompleted) _c.reverse();
  }

  @override
  void dispose() {
    (_t as CurvedAnimation).dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final live = widget.onTap != null;
    final hit = context.metrics.hit;
    Widget body = ScaleTransition(
      scale: Tween<double>(begin: 1, end: widget.dip).animate(_t),
      child: widget.child,
    );
    if (widget.padToHit) {
      body = ConstrainedBox(
        constraints: BoxConstraints(minWidth: hit, minHeight: hit),
        child: Align(widthFactor: 1, heightFactor: 1, child: body),
      );
    }
    return Semantics(
      button: true,
      enabled: live,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.excludeSemantics,
      onTap: widget.onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: live ? _down : null,
        onTapUp: live ? (_) => _release() : null,
        onTapCancel: live ? _release : null,
        onTap: live
            ? () {
                AppHaptics.tap();
                widget.onTap!();
              }
            : null,
        child: body,
      ),
    );
  }
}
