import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brand,
    required this.action,
    required this.onAction,
    required this.tint,
    required this.background,
    required this.unreadCard,
    required this.readCard,
    required this.unreadBorder,
    required this.outline,
    required this.ink,
    required this.readInk,
    required this.mutedInk,
    required this.readMuted,
    required this.danger,
    required this.dangerTint,
    required this.skeleton,
    required this.snackBar,
    required this.onSnackBar,
    required this.snackAction,
  });

  // brand teal is for shapes, text and buttons use the darker action
  final Color brand;
  final Color action;
  final Color onAction;
  final Color tint;
  final Color background;
  final Color unreadCard;
  final Color readCard;
  final Color unreadBorder;
  final Color outline;
  final Color ink;
  final Color readInk;
  final Color mutedInk;
  final Color readMuted;
  final Color danger;
  final Color dangerTint;
  final Color skeleton;
  final Color snackBar;
  final Color onSnackBar;
  final Color snackAction;

  static const light = AppColors(
    brand: Color(0xFF0891B2),
    action: Color(0xFF0E7490),
    onAction: Color(0xFFFFFFFF),
    tint: Color(0xFFE6F6FA),
    background: Color(0xFFF7FBFC),
    unreadCard: Color(0xFFFFFFFF),
    readCard: Color(0xFFEFF5F7),
    unreadBorder: Color(0xFFB7DDE6),
    outline: Color(0xFF5F8FA0),
    ink: Color(0xFF0F2530),
    readInk: Color(0xFF475D68),
    mutedInk: Color(0xFF45606C),
    readMuted: Color(0xFF53697A),
    danger: Color(0xFFE5484D),
    dangerTint: Color(0xFFFDEBEC),
    skeleton: Color(0xFFE1EAEE),
    snackBar: Color(0xFF0F2530),
    onSnackBar: Color(0xFFFFFFFF),
    snackAction: Color(0xFFFFB454),
  );

  static const dark = AppColors(
    brand: Color(0xFF22B8D8),
    action: Color(0xFF5AD0E8),
    onAction: Color(0xFF04222B),
    tint: Color(0xFF123B47),
    background: Color(0xFF0A161C),
    unreadCard: Color(0xFF14272F),
    readCard: Color(0xFF0F1E24),
    unreadBorder: Color(0xFF285564),
    outline: Color(0xFF5A8A9A),
    ink: Color(0xFFE8F3F7),
    readInk: Color(0xFF9DB3BD),
    mutedInk: Color(0xFFA7BDC7),
    readMuted: Color(0xFF8CA3AE),
    danger: Color(0xFFFF7A7F),
    dangerTint: Color(0xFF3A1E21),
    skeleton: Color(0xFF1C323B),
    snackBar: Color(0xFFE8F3F7),
    onSnackBar: Color(0xFF0F2530),
    snackAction: Color(0xFF9A5200),
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      brand: mix(brand, other.brand),
      action: mix(action, other.action),
      onAction: mix(onAction, other.onAction),
      tint: mix(tint, other.tint),
      background: mix(background, other.background),
      unreadCard: mix(unreadCard, other.unreadCard),
      readCard: mix(readCard, other.readCard),
      unreadBorder: mix(unreadBorder, other.unreadBorder),
      outline: mix(outline, other.outline),
      ink: mix(ink, other.ink),
      readInk: mix(readInk, other.readInk),
      mutedInk: mix(mutedInk, other.mutedInk),
      readMuted: mix(readMuted, other.readMuted),
      danger: mix(danger, other.danger),
      dangerTint: mix(dangerTint, other.dangerTint),
      skeleton: mix(skeleton, other.skeleton),
      snackBar: mix(snackBar, other.snackBar),
      onSnackBar: mix(onSnackBar, other.onSnackBar),
      snackAction: mix(snackAction, other.snackAction),
    );
  }
}
