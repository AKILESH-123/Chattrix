import 'package:flutter/material.dart';

/// Smooth abstract multi-layer lavender waves for the bottom of the splash screen.
/// Occupies approximately the bottom 12–18% of the screen.
class BottomLavenderWaves extends StatelessWidget {
  final double animationOffset;

  const BottomLavenderWaves({
    super.key,
    this.animationOffset = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _LavenderWavesPainter(
          animationOffset: animationOffset,
          isDark: isDark,
        ),
      ),
    );
  }
}

class _LavenderWavesPainter extends CustomPainter {
  final double animationOffset;
  final bool isDark;

  _LavenderWavesPainter({
    required this.animationOffset,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Layer 1: Back soft wave
    final path1 = Path();
    final h1 = h * 0.78;
    path1.moveTo(0, h1);
    path1.cubicTo(
      w * 0.22,
      h1 - 26 + animationOffset * 6,
      w * 0.48,
      h1 + 22 - animationOffset * 5,
      w * 0.76,
      h1 - 10 + animationOffset * 4,
    );
    path1.cubicTo(
      w * 0.90,
      h1 - 24,
      w * 0.96,
      h1 + 6,
      w,
      h1 + 2,
    );
    path1.lineTo(w, h);
    path1.lineTo(0, h);
    path1.close();

    final paint1 = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [
                const Color(0xFF111827),
                const Color(0xFF171D2B),
              ]
            : [
                const Color(0xFFF1EDFF),
                const Color(0xFFE8DEFF),
              ],
      ).createShader(Rect.fromLTWH(0, h1 - 30, w, h - h1 + 30))
      ..style = PaintingStyle.fill;
    canvas.drawPath(path1, paint1);

    // Layer 2: Mid-depth wave
    final path2 = Path();
    final h2 = h * 0.83;
    path2.moveTo(0, h2 + 8);
    path2.cubicTo(
      w * 0.28,
      h2 + 28 - animationOffset * 7,
      w * 0.52,
      h2 - 26 + animationOffset * 6,
      w * 0.78,
      h2 + 14 - animationOffset * 5,
    );
    path2.cubicTo(
      w * 0.90,
      h2 + 30,
      w * 0.96,
      h2 - 8,
      w,
      h2 - 4,
    );
    path2.lineTo(w, h);
    path2.lineTo(0, h);
    path2.close();

    final paint2 = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? [
                const Color(0xFF171D2B),
                const Color(0xFF211A3A),
              ]
            : [
                const Color(0xFFDED5FF),
                const Color(0xFFC5B5FF),
              ],
      ).createShader(Rect.fromLTWH(0, h2 - 30, w, h - h2 + 30))
      ..style = PaintingStyle.fill;
    canvas.drawPath(path2, paint2);

    // Layer 3: Foreground vibrant accent wave
    final path3 = Path();
    final h3 = h * 0.88;
    path3.moveTo(0, h3 + 18);
    path3.cubicTo(
      w * 0.20,
      h3 + 34 - animationOffset * 5,
      w * 0.58,
      h3 - 16 + animationOffset * 6,
      w * 0.82,
      h3 + 24 - animationOffset * 4,
    );
    path3.cubicTo(
      w * 0.92,
      h3 + 38,
      w * 0.98,
      h3 + 12,
      w,
      h3 + 16,
    );
    path3.lineTo(w, h);
    path3.lineTo(0, h);
    path3.close();

    final paint3 = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [
                const Color(0xFF211A3A),
                const Color(0xFF3B2975),
                const Color(0xFF5B43B6),
              ]
            : [
                const Color(0xFFC5B5FF),
                const Color(0xFF9E7FFF),
                const Color(0xFF8B6CFF),
              ],
      ).createShader(Rect.fromLTWH(0, h3 - 20, w, h - h3 + 20))
      ..style = PaintingStyle.fill;
    canvas.drawPath(path3, paint3);
  }

  @override
  bool shouldRepaint(covariant _LavenderWavesPainter oldDelegate) {
    return oldDelegate.animationOffset != animationOffset;
  }
}
