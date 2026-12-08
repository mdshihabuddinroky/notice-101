import 'package:flutter/material.dart';

@immutable
class AppMetrics extends ThemeExtension<AppMetrics> {
  const AppMetrics();

  final double s4 = 4;
  final double s8 = 8;
  final double s12 = 12;
  final double s16 = 16;
  final double s24 = 24;
  final double s32 = 32;
  final double s48 = 48;
  final double gutter = 20;
  final double hit = 44;
  final double radiusCard = 18;
  final double radiusTile = 12;
  final double radiusChip = 22;
  final double radiusSheet = 28;

  @override
  AppMetrics copyWith() => this;

  @override
  AppMetrics lerp(AppMetrics? other, double t) => this;
}
