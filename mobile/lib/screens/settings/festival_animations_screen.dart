import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/services/seasonal_theme_manager.dart';

class _FestivalScheduleItem {
  final String name;
  final String emoji;
  final String dateRange;
  final bool isFestival;
  final bool isActive;
  final Color accentColor;

  const _FestivalScheduleItem({
    required this.name,
    required this.emoji,
    required this.dateRange,
    required this.isFestival,
    required this.isActive,
    required this.accentColor,
  });
}

/// Read-only Festival & Seasonal Animations schedule inside Settings.
/// Users can view start/end dates and which animation is currently active,
/// but cannot edit or disable them manually.
class FestivalAnimationsScreen extends StatelessWidget {
  const FestivalAnimationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeTheme = SeasonalThemeManager.resolveForDate();
    final primary = Theme.of(context).colorScheme.primary;
    final cardColor = isDark ? const Color(0xFF191F2D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2B3247) : const Color(0xFFEDE7FF);
    final textMain = Theme.of(context).colorScheme.onSurface;
    final textSub = isDark ? const Color(0xFFA0A6B5) : const Color(0xFF6B7280);

    final schedules = <_FestivalScheduleItem>[
      _FestivalScheduleItem(
        name: 'Merry Christmas',
        emoji: '🎄',
        dateRange: 'Dec 20 – Dec 26',
        isFestival: true,
        isActive: activeTheme.label == 'Merry Christmas',
        accentColor: const Color(0xFFDC2626),
      ),
      _FestivalScheduleItem(
        name: 'Happy New Year',
        emoji: '🎆',
        dateRange: 'Dec 30 – Jan 2',
        isFestival: true,
        isActive: activeTheme.label == 'Happy New Year',
        accentColor: const Color(0xFF7047EB),
      ),
      _FestivalScheduleItem(
        name: 'Happy Pongal',
        emoji: '🌾',
        dateRange: 'Jan 13 – Jan 17',
        isFestival: true,
        isActive: activeTheme.label == 'Happy Pongal',
        accentColor: const Color(0xFFEA580C),
      ),
      _FestivalScheduleItem(
        name: 'Republic Day',
        emoji: '🇮🇳',
        dateRange: 'Jan 25 – Jan 27',
        isFestival: true,
        isActive: activeTheme.label == 'Republic Day',
        accentColor: const Color(0xFFFF9933),
      ),
      _FestivalScheduleItem(
        name: "Valentine's Day",
        emoji: '💜',
        dateRange: 'Feb 12 – Feb 15',
        isFestival: true,
        isActive: activeTheme.label == "Valentine's Day",
        accentColor: const Color(0xFFEC4899),
      ),
      _FestivalScheduleItem(
        name: 'Happy Holi',
        emoji: '🎨',
        dateRange: 'Mar 2 – Mar 26',
        isFestival: true,
        isActive: activeTheme.label == 'Happy Holi',
        accentColor: const Color(0xFF8B5CF6),
      ),
      _FestivalScheduleItem(
        name: 'Independence Day',
        emoji: '🇮🇳',
        dateRange: 'Aug 13 – Aug 16',
        isFestival: true,
        isActive: activeTheme.label == 'Independence Day',
        accentColor: const Color(0xFF138808),
      ),
      _FestivalScheduleItem(
        name: 'Happy Diwali',
        emoji: '🪔',
        dateRange: 'Oct 18 – Nov 12',
        isFestival: true,
        isActive: activeTheme.label == 'Happy Diwali',
        accentColor: const Color(0xFFF59E0B),
      ),
      _FestivalScheduleItem(
        name: 'Winter Vibes',
        emoji: '❄️',
        dateRange: 'Dec 1 – Feb 28',
        isFestival: false,
        isActive: activeTheme.label == 'Winter Vibes',
        accentColor: const Color(0xFF38BDF8),
      ),
      _FestivalScheduleItem(
        name: 'Sunny Days (Summer)',
        emoji: '☀️',
        dateRange: 'Mar 1 – May 31',
        isFestival: false,
        isActive: activeTheme.label == 'Sunny Days',
        accentColor: const Color(0xFFF59E0B),
      ),
      _FestivalScheduleItem(
        name: 'Monsoon Season',
        emoji: '🌧️',
        dateRange: 'Jun 1 – Sep 30',
        isFestival: false,
        isActive: activeTheme.label == 'Monsoon Season',
        accentColor: const Color(0xFF3B82F6),
      ),
      _FestivalScheduleItem(
        name: 'Autumn Breeze',
        emoji: '🍂',
        dateRange: 'Oct 1 – Nov 30',
        isFestival: false,
        isActive: activeTheme.label == 'Autumn Breeze',
        accentColor: const Color(0xFFD97706),
      ),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Festival Animations',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: textMain),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: isDark ? 0.16 : 0.08),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: primary.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 18, color: primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'View-only schedule. Festival animations switch automatically based on your device date.',
                    style: GoogleFonts.inter(fontSize: 12.5, color: textMain),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...schedules.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: item.isActive ? primary : borderColor,
                  width: item.isActive ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: item.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(item.emoji, style: const TextStyle(fontSize: 20)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: textMain,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.dateRange} • ${item.isFestival ? 'Festival' : 'Season'}',
                          style: GoogleFonts.inter(fontSize: 12, color: textSub),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: item.isActive
                          ? const Color(0xFF10B981).withValues(alpha: 0.15)
                          : (isDark ? const Color(0xFF252B38) : const Color(0xFFF3F4F6)),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.isActive ? 'Active' : 'Scheduled',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: item.isActive ? const Color(0xFF10B981) : textSub,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
