import 'package:flutter/material.dart';

/// Social Login Button (Google, Apple, Microsoft)
/// - Clean rounded outlined button matching reference
/// - Proper brand icons / styling
/// - Generous touch targets (48px height)
class SocialLoginButton extends StatelessWidget {
  final Widget icon;
  final VoidCallback? onPressed;
  final String semanticLabel;

  const SocialLoginButton({
    super.key,
    required this.icon,
    this.onPressed,
    required this.semanticLabel,
  });

  factory SocialLoginButton.google({VoidCallback? onPressed}) {
    return SocialLoginButton(
      semanticLabel: 'Sign in with Google',
      onPressed: onPressed,
      icon: const _GoogleVectorIcon(),
    );
  }

  factory SocialLoginButton.apple({VoidCallback? onPressed}) {
    return SocialLoginButton(
      semanticLabel: 'Sign in with Apple',
      onPressed: onPressed,
      icon: const Icon(
        Icons.apple,
        size: 26,
        color: Colors.black,
      ),
    );
  }

  factory SocialLoginButton.microsoft({VoidCallback? onPressed}) {
    return SocialLoginButton(
      semanticLabel: 'Sign in with Microsoft',
      onPressed: onPressed,
      icon: const _MicrosoftIcon(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF171D2B) : Colors.white;
    final borderColor = isDark ? const Color(0xFF293244) : const Color(0xFFE5E7EB);

    Widget renderedIcon = icon;
    if (semanticLabel.contains('Apple')) {
      renderedIcon = Icon(
        Icons.apple,
        size: 26,
        color: isDark ? Colors.white : Colors.black,
      );
    }

    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            width: 68,
            height: 50,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: borderColor,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: (isDark ? const Color(0xFF7C5CFF) : const Color(0xFF6C4DF6))
                      .withValues(alpha: isDark ? 0.08 : 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(child: renderedIcon),
          ),
        ),
      ),
    );
  }
}

class _MicrosoftIcon extends StatelessWidget {
  const _MicrosoftIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 8, height: 8, color: const Color(0xFFF25022)),
              const SizedBox(width: 2),
              Container(width: 8, height: 8, color: const Color(0xFF7FBA00)),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 8, height: 8, color: const Color(0xFF00A4EF)),
              const SizedBox(width: 2),
              Container(width: 8, height: 8, color: const Color(0xFFFFB900)),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoogleVectorIcon extends StatelessWidget {
  const _GoogleVectorIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 20,
      height: 20,
      child: CustomPaint(
        painter: _GooglePainter(),
      ),
    );
  }
}

class _GooglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final redPaint = Paint()..color = const Color(0xFFEA4335)..style = PaintingStyle.fill;
    final yellowPaint = Paint()..color = const Color(0xFFFBBC05)..style = PaintingStyle.fill;
    final greenPaint = Paint()..color = const Color(0xFF34A853)..style = PaintingStyle.fill;
    final bluePaint = Paint()..color = const Color(0xFF4285F4)..style = PaintingStyle.fill;

    // Draw Google 4-color arcs
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, -0.78, 1.57, true, redPaint);
    canvas.drawArc(rect, 0.79, 1.57, true, yellowPaint);
    canvas.drawArc(rect, 2.36, 1.57, true, greenPaint);
    canvas.drawArc(rect, 3.93, 1.57, true, bluePaint);

    // Inner white cutout
    final innerWhite = Paint()..color = Colors.white..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.58, innerWhite);

    // Right horizontal bar
    final barRect = Rect.fromLTWH(center.dx - 1, center.dy - radius * 0.22, radius + 1, radius * 0.44);
    canvas.drawRect(barRect, bluePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

