import 'package:flutter/material.dart';
import 'package:notice101/common/motion/snap.dart';
import 'package:notice101/common/style/app_theme.dart';

class Pulse extends StatefulWidget {
  const Pulse({super.key, required this.child});

  final Widget child;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  late final CurvedAnimation _curved = CurvedAnimation(parent: _c, curve: Curves.easeInOut);
  late final Animation<double> _opacity = Tween<double>(begin: 1, end: 0.5).animate(_curved);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Snap.still(context)) {
      _c.stop();
      _started = false;
    } else if (!_started) {
      _started = true;
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(opacity: _opacity, child: widget.child);
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, required this.height, this.radius = 8});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(color: context.colors.skeleton, borderRadius: BorderRadius.circular(radius)),
  );
}
