import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Top-right 3D Communication Illustration matching the reference:
/// - Friendly 3D character in purple hoodie with smartphone
/// - Soft lavender circular background
/// - Speech bubble with "Let's Chat" + heart icon
/// - Typing dots bubble
/// - Soft handwriting text "Good Conversations Brighter Days" below
class LoginCharacterIllustration extends StatelessWidget {
  final double size;

  const LoginCharacterIllustration({
    super.key,
    this.size = 170.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: size * 1.05,
      height: size * 1.35,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topRight,
        children: [
          // 1. Circular Background Glow
          Positioned(
            right: 0,
            top: 4,
            child: Container(
              width: size * 0.92,
              height: size * 0.92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: isDark
                      ? [
                          const Color(0xFF211A3A),
                          const Color(0xFF171D2B),
                          const Color(0xFF0B0F19),
                        ]
                      : [
                          const Color(0xFFEDE7FF),
                          const Color(0xFFE4D9FF),
                          const Color(0xFFFAF8FF),
                        ],
                  stops: const [0.3, 0.75, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? const Color(0xFF7C5CFF) : const Color(0xFF6C4DF6))
                        .withValues(alpha: isDark ? 0.22 : 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
            ),
          ),

          // 2. Character Image (Clipped inside rounded circular frame)
          Positioned(
            right: 2,
            top: 6,
            child: ClipOval(
              child: SizedBox(
                width: size * 0.88,
                height: size * 0.88,
                child: Image.asset(
                  'assets/images/login_character.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: isDark ? const Color(0xFF171D2B) : const Color(0xFFEDE7FF),
                      child: Icon(
                        Icons.person_rounded,
                        size: 64,
                        color: isDark ? const Color(0xFF9B82FF) : const Color(0xFF6C4DF6),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // 3. Floating Bubble: "Let's Chat ❤️"
          Positioned(
            right: size * 0.46,
            top: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF7C5CFF) : const Color(0xFF7C5CF6),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? const Color(0xFF7C5CFF) : const Color(0xFF6C4DF6))
                        .withValues(alpha: 0.28),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Let's\nChat",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.favorite_rounded,
                    color: Colors.white,
                    size: 11,
                  ),
                ],
              ),
            ),
          ),

          // 4. Floating Typing Bubble with 3 Dots
          Positioned(
            right: size * 0.54,
            top: size * 0.36,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF171D2B) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: isDark ? Border.all(color: const Color(0xFF293244)) : null,
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? const Color(0xFF7C5CFF) : const Color(0xFF6C4DF6))
                        .withValues(alpha: isDark ? 0.25 : 0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDot(isDark ? const Color(0xFF9B82FF) : const Color(0xFF7C5CF6)),
                  const SizedBox(width: 3),
                  _buildDot(isDark ? const Color(0xFF9B82FF) : const Color(0xFF7C5CF6)),
                  const SizedBox(width: 3),
                  _buildDot(isDark ? const Color(0xFF9B82FF) : const Color(0xFF7C5CF6)),
                ],
              ),
            ),
          ),

          // 5. Script Slogan "Good Conversations Brighter Days"
          Positioned(
            right: 0,
            top: size * 0.90,
            child: Transform.rotate(
              angle: -0.06,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Good',
                    style: GoogleFonts.caveat(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFF9B82FF) : const Color(0xFF8B5CF6),
                      height: 0.9,
                    ),
                  ),
                  Text(
                    'Conversations',
                    style: GoogleFonts.caveat(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFF9B82FF) : const Color(0xFF8B5CF6),
                      height: 1.0,
                    ),
                  ),
                  Text(
                    'Brighter Days',
                    style: GoogleFonts.caveat(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFF9B82FF) : const Color(0xFF8B5CF6),
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(Color color) {
    return Container(
      width: 4.5,
      height: 4.5,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
