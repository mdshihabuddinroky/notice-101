import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract final class AppHaptics {
  static void tap() => _fire(HapticFeedback.lightImpact);

  static void select() => _fire(HapticFeedback.selectionClick);

  static void confirm() => _fire(HapticFeedback.mediumImpact);

  static void error() => _fire(_isAndroid ? HapticFeedback.vibrate : HapticFeedback.errorNotification);

  static bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  static void _fire(Future<void> Function() haptic) {
    if (kIsWeb) return;
    haptic().catchError((Object _) {});
  }
}
