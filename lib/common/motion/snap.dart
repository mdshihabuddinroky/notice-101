import 'package:flutter/widgets.dart';

class Snap {
  Snap._();

  static const fast = Duration(milliseconds: 110);
  static const settle = Duration(milliseconds: 340);
  static const flight = Duration(milliseconds: 420);

  static const Curve curve = Cubic(0.22, 1.42, 0.36, 1);
  static const Curve dip = Cubic(0.3, 0, 0.6, 1);

  static bool still(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}
