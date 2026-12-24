import 'package:flutter/material.dart';
import '../models/seasonal_theme_model.dart';

class SeasonalThemeManager {
  /// Returns the active festival (highest priority) or seasonal theme
  /// based on the device's local date (default: India festival calendar).
  static SeasonalThemeData resolveForDate([DateTime? date]) {
    final now = (date ?? DateTime.now()).toLocal();
    final m = now.month;
    final d = now.day;

    // ── Festivals (higher priority than seasons) ───────────────────────────
    if (m == 12 && d >= 20 && d <= 26) {
      return const SeasonalThemeData(
        type: SeasonalThemeType.christmas,
        label: 'Merry Christmas',
        emoji: '🎄',
        primaryColor: Color(0xFFB91C1C),
        secondaryColor: Color(0xFF15803D),
        particleColor: Colors.white,
        isFestival: true,
      );
    }
    if ((m == 12 && d >= 30) || (m == 1 && d <= 2)) {
      return const SeasonalThemeData(
        type: SeasonalThemeType.newYear,
        label: 'Happy New Year',
        emoji: '🎆',
        primaryColor: Color(0xFF6C4DF6),
        secondaryColor: Color(0xFFF59E0B),
        particleColor: Color(0xFFFDE047),
        isFestival: true,
      );
    }
    if (m == 1 && d >= 13 && d <= 17) {
      return const SeasonalThemeData(
        type: SeasonalThemeType.pongal,
        label: 'Happy Pongal',
        emoji: '🌾',
        primaryColor: Color(0xFFEA580C),
        secondaryColor: Color(0xFFEAB308),
        particleColor: Color(0xFFFDE68A),
        isFestival: true,
      );
    }
    if (m == 1 && d >= 25 && d <= 27) {
      return const SeasonalThemeData(
        type: SeasonalThemeType.republicDay,
        label: 'Republic Day',
        emoji: '🇮🇳',
        primaryColor: Color(0xFFFF9933),
        secondaryColor: Color(0xFF138808),
        particleColor: Colors.white,
        isFestival: true,
      );
    }
    if (m == 2 && d >= 12 && d <= 15) {
      return const SeasonalThemeData(
        type: SeasonalThemeType.valentines,
        label: "Valentine's Day",
        emoji: '💜',
        primaryColor: Color(0xFFEC4899),
        secondaryColor: Color(0xFF9333EA),
        particleColor: Color(0xFFFBCFE8),
        isFestival: true,
      );
    }
    if (m == 3 && d >= 2 && d <= 26) {
      return const SeasonalThemeData(
        type: SeasonalThemeType.holi,
        label: 'Happy Holi',
        emoji: '🎨',
        primaryColor: Color(0xFFEC4899),
        secondaryColor: Color(0xFF7047EB),
        particleColor: Color(0xFF22D3EE),
        isFestival: true,
      );
    }
    if (m == 8 && d >= 13 && d <= 16) {
      return const SeasonalThemeData(
        type: SeasonalThemeType.independenceDay,
        label: 'Independence Day',
        emoji: '🇮🇳',
        primaryColor: Color(0xFFFF9933),
        secondaryColor: Color(0xFF138808),
        particleColor: Colors.white,
        isFestival: true,
      );
    }
    if ((m == 10 && d >= 18) || (m == 11 && d <= 12)) {
      return const SeasonalThemeData(
        type: SeasonalThemeType.diwali,
        label: 'Happy Diwali',
        emoji: '🪔',
        primaryColor: Color(0xFFF59E0B),
        secondaryColor: Color(0xFF7047EB),
        particleColor: Color(0xFFFDE047),
        isFestival: true,
      );
    }

    // ── Regional Seasons (India default) ───────────────────────────────────
    if (m == 12 || m == 1 || m == 2) {
      return const SeasonalThemeData(
        type: SeasonalThemeType.winter,
        label: 'Winter Vibes',
        emoji: '❄️',
        primaryColor: Color(0xFF6366F1),
        secondaryColor: Color(0xFF38BDF8),
        particleColor: Colors.white,
      );
    }
    if (m >= 3 && m <= 5) {
      return const SeasonalThemeData(
        type: SeasonalThemeType.summer,
        label: 'Sunny Days',
        emoji: '☀️',
        primaryColor: Color(0xFFF59E0B),
        secondaryColor: Color(0xFF8B5CF6),
        particleColor: Color(0xFFFDE68A),
      );
    }
    if (m >= 6 && m <= 9) {
      return const SeasonalThemeData(
        type: SeasonalThemeType.monsoon,
        label: 'Monsoon Season',
        emoji: '🌧️',
        primaryColor: Color(0xFF3B82F6),
        secondaryColor: Color(0xFF6366F1),
        particleColor: Color(0xFFBAE6FD),
      );
    }
    return const SeasonalThemeData(
      type: SeasonalThemeType.autumn,
      label: 'Autumn Breeze',
      emoji: '🍂',
      primaryColor: Color(0xFFD97706),
      secondaryColor: Color(0xFF7C3AED),
      particleColor: Color(0xFFFCD34D),
    );
  }
}
