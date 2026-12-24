import 'package:flutter/material.dart';

enum SeasonalThemeType {
  christmas,
  newYear,
  pongal,
  republicDay,
  valentines,
  holi,
  independenceDay,
  diwali,
  winter,
  spring,
  summer,
  monsoon,
  autumn,
}

class SeasonalThemeData {
  final SeasonalThemeType type;
  final String label;
  final String emoji;
  final Color primaryColor;
  final Color secondaryColor;
  final Color particleColor;
  final bool isFestival;

  const SeasonalThemeData({
    required this.type,
    required this.label,
    required this.emoji,
    required this.primaryColor,
    required this.secondaryColor,
    required this.particleColor,
    this.isFestival = false,
  });
}
