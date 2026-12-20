import 'package:flutter/material.dart';

/// Top-right 3D Communication Illustration for Signup matching the reference:
/// - Friendly 3D young girl in purple hoodie with smartphone
/// - Soft lavender circular background
/// - Speech bubble: "Good People Great Chats ❤️"
/// - Floating group/community badge (users icon)
/// - Communication accent lines
class SignupCharacterIllustration extends StatelessWidget {
  final double size;

  const SignupCharacterIllustration({
    super.key,
    this.size = 175.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: size * 1.05,
      height: size * 1.18,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topRight,
        children: [
          // 1. Circular Background Glow
          Positioned(
            right: 0,
            top: 6,
            child: Container(
              width: size * 0.94,
              height: size * 0.94,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: isDark
                      ? const [
                          Color(0xFF211A3A),
                          Color(0xFF171D2B),
                          Color(0xFF0B0F19),
                        ]
                      : const [
                          Color(0xFFEDE7FF),
                          Color(0xFFE4D9FF),
                          Color(0xFFFAF8FF),
                        ],
                  stops: const [0.35, 0.75, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isDark ? const Color(0xFF7C5CFF) : const Color(0xFF6C4DF6))
                        .withValues(alpha: isDark ? 0.22 : 0.14),
                    blurRadius: 26,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
            ),
          ),

          // 2. Character Image (Clipped inside circular frame)
          Positioned(
            right: 2,
            top: 8,
            child: ClipOval(
              child: SizedBox(
                width: size * 0.90,
                height: size * 0.90,
                child: Image.asset(
                  'assets/images/signup_character.jpg',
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

          // 3. Floating Speech Bubble: "Good People Great Chats ❤️"
          Positioned(
            right: size * 0.44,
            top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF6C4DF6),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C4DF6).withValues(alpha: 0.32),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    'Good\nPeople\nGreat Chats',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      height: 1.15,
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

          // 4. Floating Community / Users Badge
          Positioned(
            right: size * 0.04,
            top: size * 0.48,
            child: Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C4DF6).withValues(alpha: 0.18),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: const Color(0xFFEDE7FF),
                  width: 1.2,
                ),
              ),
              child: const Icon(
                Icons.people_alt_rounded,
                color: Color(0xFF6C4DF6),
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
