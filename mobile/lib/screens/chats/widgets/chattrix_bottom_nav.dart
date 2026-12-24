import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/models/navbar_item_model.dart';
import 'package:chattrix/core/services/navbar_config_provider.dart';
import 'package:chattrix/core/services/navigation_badge_provider.dart';
import 'package:chattrix/screens/chats/widgets/seasonal_animation_banner.dart';

/// Floating Instagram-style pill-shaped Bottom Navigation Bar:
/// - Chats (with unread badge)
/// - Calls (with missed calls badge)
/// - Contacts (with pending contact requests badge)
/// - Settings
/// - Adapts automatically to Light Mode and Dark Mode via Theme.of(context)
class ChattrixBottomNav extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int? unreadChatsCount;
  final int? pendingContactRequestsCount;
  final int? missedCallsCount;
  final List<NavbarItemModel>? items;

  const ChattrixBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.unreadChatsCount,
    this.pendingContactRequestsCount,
    this.missedCallsCount,
    this.items,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final navBg = isDark ? const Color(0xFF202127) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.04);

    final badges = ref.watch(navBadgesProvider);
    final actualChatsCount = unreadChatsCount ?? badges.unreadChatsCount;
    final actualContactsCount =
        pendingContactRequestsCount ?? badges.pendingContactRequestsCount;
    final actualCallsCount = missedCallsCount ?? badges.missedCallsCount;

    final List<NavbarItemModel> navItems =
        items ?? ref.watch(navbarConfigProvider);

    int badgeFor(String dest) {
      switch (dest.toLowerCase()) {
        case 'chats':
          return actualChatsCount;
        case 'calls':
          return actualCallsCount;
        case 'contacts':
          return actualContactsCount;
        default:
          return 0;
      }
    }

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SeasonalAnimationBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: Container(
          height: 68,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: navBg,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: borderColor, width: 1),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.45)
                    : const Color(0xFF7652F5).withValues(alpha: 0.12),
                blurRadius: 24,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
              if (!isDark)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(navItems.length, (i) {
              final item = navItems[i];
              return _buildNavItem(
                context,
                index: i,
                icon: item.iconData,
                label: item.label,
                badgeCount: badgeFor(item.destination),
              );
            }),
          ),
        ),
      ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required int index,
    required IconData icon,
    required String label,
    int badgeCount = 0,
  }) {
    final isSelected = currentIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const lightActiveColor = Color(0xFF7652F5);
    final activeColor = isDark ? Colors.white : lightActiveColor;
    final inactiveColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF8E929B);
    final activeBgColor = isDark
        ? const Color(0xFF34343D)
        : lightActiveColor.withValues(alpha: 0.12);
    final navBg = isDark ? const Color(0xFF202127) : Colors.white;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            vertical: 12,
            horizontal: isSelected ? 18 : 14,
          ),
          decoration: BoxDecoration(
            color: isSelected ? activeBgColor : Colors.transparent,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: isSelected ? 1.05 : 1.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutBack,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      icon,
                      size: 22,
                      color: isSelected ? activeColor : inactiveColor,
                    ),
                    if (badgeCount > 0)
                      Positioned(
                        right: -9,
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected ? activeBgColor : navBg,
                              width: 1.5,
                            ),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Center(
                            child: Text(
                              badgeCount > 99 ? '99+' : '$badgeCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (isSelected) ...[
                const SizedBox(width: 8),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: activeColor,
                    height: 1.1,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
