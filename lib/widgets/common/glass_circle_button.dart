import 'dart:io' show Platform;
import 'dart:ui';

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';
import 'package:notice101/common/motion/app_haptics.dart';
import 'package:notice101/common/style/app_theme.dart';
import 'package:notice101/widgets/common/press.dart';

class GlassCircleButton extends StatelessWidget {
  const GlassCircleButton({
    super.key,
    required this.icon,
    required this.symbol,
    required this.label,
    required this.onTap,
  });

  final IconData icon;

  // the SF Symbol used by the native glass button
  final String symbol;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final size = context.metrics.hit;
    // iOS only: the package also says yes on macOS, which would break host tests
    if (Platform.isIOS && PlatformVersion.isIOS26OrLater) {
      return SizedBox(
        width: size,
        height: size,
        child: CNButton.icon(
          icon: CNSymbol(symbol, size: 18, color: colors.action),
          tint: colors.action,
          semanticLabel: label,
          config: CNButtonConfig(style: CNButtonStyle.glass, width: size, minHeight: size),
          onPressed: () {
            AppHaptics.tap();
            onTap();
          },
        ),
      );
    }
    return Press(
      onTap: onTap,
      semanticLabel: label,
      excludeSemantics: true,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.tint.withValues(alpha: 0.85),
              border: Border.all(color: colors.unreadBorder.withValues(alpha: 0.6)),
            ),
            child: Icon(icon, size: 22, color: colors.action),
          ),
        ),
      ),
    );
  }
}
