import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Premium Coming Soon screen displayed when a dynamically added navbar item
/// (e.g. Games, Groups, Status, Communities, Discover, Wallet, Help & Support)
/// does not yet have a dedicated screen implemented.
class ComingSoonTabScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? description;

  const ComingSoonTabScreen({
    super.key,
    required this.title,
    required this.icon,
    this.description,
  });

  String get _defaultDescription {
    final lower = title.toLowerCase();
    if (lower.contains('game')) {
      return 'Fun multiplayer mini-games with your Chattrix friends are on the way. Stay tuned!';
    }
    if (lower.contains('group')) {
      return 'Enhanced group chats, polls, and community tools are coming very soon.';
    }
    if (lower.contains('status')) {
      return 'Share moments, photos, and updates with your contacts effortlessly.';
    }
    if (lower.contains('wallet')) {
      return 'Secure rewards and quick transfers are under development.';
    }
    return 'We are crafting something awesome for $title. Check back soon!';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final textMain = Theme.of(context).colorScheme.onSurface;
    final textSub = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final cardColor = isDark ? const Color(0xFF191F2D) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2B3247) : const Color(0xFFEDE7FF);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: isDark ? 0.16 : 0.08),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Glowing icon container
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          primary.withValues(alpha: isDark ? 0.30 : 0.16),
                          const Color(0xFF9B7BFF)
                              .withValues(alpha: isDark ? 0.20 : 0.10),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: primary.withValues(alpha: 0.28),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(icon, size: 40, color: primary),
                  ),
                  const SizedBox(height: 20),

                  // Coming Soon pill badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: isDark ? 0.22 : 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 14,
                          color: primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'COMING SOON',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Title
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: textMain,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Description
                  Text(
                    description ?? _defaultDescription,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      height: 1.5,
                      color: textSub,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
