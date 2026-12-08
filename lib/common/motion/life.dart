import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:notice101/common/motion/snap.dart';

class Roll extends StatefulWidget {
  const Roll(this.text, {super.key, required this.style, this.value});

  final String text;
  final TextStyle style;

  final int? value;

  @override
  State<Roll> createState() => _RollState();
}

class _RollState extends State<Roll> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Snap.settle, value: 1);
  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: Snap.curve);
  String? _from;
  double _dir = 1;

  @override
  void didUpdateWidget(Roll old) {
    super.didUpdateWidget(old);
    if (old.text == widget.text) return;
    if (Snap.still(context)) {
      _c.value = 1;
      return;
    }
    _from = old.text;
    _dir = (widget.value ?? 0) >= (old.value ?? 0) ? 1 : -1;
    _c.forward(from: 0).whenComplete(() {
      if (mounted) setState(() => _from = null);
    });
  }

  @override
  void dispose() {
    (_t as CurvedAnimation).dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = Text(widget.text, maxLines: 1, softWrap: false, style: widget.style);
    final from = _from;
    if (from == null) return now;
    return ClipRect(
      child: AnimatedBuilder(
        animation: _t,
        builder: (context, _) {
          final t = _t.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              FractionalTranslation(
                translation: Offset(0, _dir * (1 - t)),
                child: Opacity(opacity: t.clamp(0.0, 1.0), child: now),
              ),
              Positioned.fill(
                child: FractionalTranslation(
                  translation: Offset(0, -_dir * t),
                  child: Opacity(
                    opacity: math.max(0, 1 - t * 1.4),
                    child: Align(child: Text(from, maxLines: 1, softWrap: false, style: widget.style)),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class Pop extends StatefulWidget {
  const Pop({super.key, required this.trigger, required this.child, this.from = 0.8});

  final Object? trigger;
  final Widget child;
  final double from;

  @override
  State<Pop> createState() => _PopState();
}

class _PopState extends State<Pop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Snap.settle, value: 1);
  late final Animation<double> _curved = CurvedAnimation(parent: _c, curve: Snap.curve);

  @override
  void didUpdateWidget(Pop old) {
    super.didUpdateWidget(old);
    if (old.trigger == widget.trigger) return;
    if (Snap.still(context)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    (_curved as CurvedAnimation).dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: Tween<double>(begin: widget.from, end: 1).animate(_curved),
    child: widget.child,
  );
}

class _ArrivalScope extends InheritedWidget {
  const _ArrivalScope({required this.clock, required super.child});

  final AnimationController clock;

  @override
  bool updateShouldNotify(_ArrivalScope old) => old.clock != clock;
}

class Arrival extends StatefulWidget {
  const Arrival({super.key, required this.child});

  final Widget child;

  static const window = Duration(milliseconds: 1200);

  @override
  State<Arrival> createState() => _ArrivalState();
}

class _ArrivalState extends State<Arrival> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Arrival.window);
  bool _started = false;

  // start here, not in build, or the first run is eaten
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Snap.still(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ArrivalScope(clock: _c, child: widget.child);
}

class Rise extends StatefulWidget {
  const Rise({super.key, required this.child, this.order = 0, this.by = 14});

  final Widget child;
  final int order;
  final double by;

  static const gap = Duration(milliseconds: 45);

  @override
  State<Rise> createState() => _RiseState();
}

class _RiseState extends State<Rise> {
  Animation<double> _t = kAlwaysCompleteAnimation;
  bool _bound = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_bound) return;
    _bound = true;
    if (Snap.still(context)) return;
    final clock = context.dependOnInheritedWidgetOfExactType<_ArrivalScope>()?.clock;
    if (clock == null) return;
    final all = Arrival.window.inMicroseconds;
    final rise = Snap.flight.inMicroseconds / all;
    final start = math.min((Rise.gap * widget.order).inMicroseconds / all, 1 - rise);
    // built after its turn: just there
    if (clock.value >= start + rise) return;
    _t = CurvedAnimation(parent: clock, curve: Interval(start, start + rise));
  }

  @override
  void dispose() {
    final t = _t;
    if (t is CurvedAnimation) t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    child: widget.child,
    builder: (context, child) {
      final t = _t.value;
      return Opacity(
        opacity: Curves.easeOut.transform((t / 0.6).clamp(0.0, 1.0)),
        child: Transform.translate(offset: Offset(0, widget.by * (1 - Snap.curve.transform(t))), child: child),
      );
    },
  );
}
