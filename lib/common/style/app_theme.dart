import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:notice101/common/style/app_colors.dart';
import 'package:notice101/common/style/app_metrics.dart';

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  AppMetrics get metrics => Theme.of(this).extension<AppMetrics>()!;
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.light ? AppColors.light : AppColors.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: c.brand,
    brightness: brightness,
  ).copyWith(primary: c.action, onPrimary: c.onAction, surface: c.background, onSurface: c.ink, error: c.danger);
  const metrics = AppMetrics();
  final type = Typography.material2021(platform: defaultTargetPlatform);
  final base = ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    // Material's wide letter spacing looks loose, so drop it
    typography: type.copyWith(
      englishLike: type.englishLike.apply(letterSpacingFactor: 0),
      dense: type.dense.apply(letterSpacingFactor: 0),
      tall: type.tall.apply(letterSpacingFactor: 0),
    ),
  );
  return base.copyWith(
    scaffoldBackgroundColor: c.background,
    splashFactory: NoSplash.splashFactory,
    textTheme: base.textTheme.apply(bodyColor: c.ink, displayColor: c.ink),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.background,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(metrics.radiusSheet))),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.snackBar,
      contentTextStyle: TextStyle(color: c.onSnackBar, fontSize: 14, height: 1.4),
      actionTextColor: c.snackAction,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    extensions: [c, metrics],
  );
}
