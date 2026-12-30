import 'dart:math';
import 'package:flutter/material.dart';
import 'package:chattrix/core/models/seasonal_theme_model.dart';
import 'package:chattrix/core/services/seasonal_theme_manager.dart';

/// Animated festival scene positioned directly above Chattrix's floating
/// bottom navigation bar:
/// - Stationary trees / festive props on left & right edges
/// - Falling particles (snowflakes, sparkles, petals, rain)
/// - Animated character (Santa with gift sleigh in December, Pongal pot/mascot
///   in January, Diya in Diwali, etc.) walking smoothly LEFT -> RIGHT with a
///   natural bounce cycle and seamless loop.
/// - Zero extra dependencies; pauses automatically when app is backgrounded.
class SeasonalAnimationBanner extends StatefulWidget {
  const SeasonalAnimationBanner({super.key});

  @override
  State<SeasonalAnimationBanner> createState() =>
      _SeasonalAnimationBannerState();
}

class _SeasonalAnimationBannerState extends State<SeasonalAnimationBanner>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;
  late SeasonalThemeData _theme;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _theme = SeasonalThemeManager.resolveForDate();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() {
        _theme = SeasonalThemeManager.resolveForDate();
      });
      if (!_controller.isAnimating) _controller.repeat();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: SizedBox(
          height: 70,
          width: double.infinity,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (_, _) {
              return CustomPaint(
                painter: _FestivalScenePainter(
                  progress: _controller.value,
                  theme: _theme,
                  isDark: isDark,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FestivalScenePainter extends CustomPainter {
  final double progress;
  final SeasonalThemeData theme;
  final bool isDark;

  _FestivalScenePainter({
    required this.progress,
    required this.theme,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final groundY = size.height - 6;

    // 1. Stationary left & right trees + gifts (matching reference)
    _drawPineTree(canvas, Offset(28, groundY), 0.95);
    _drawGiftBox(canvas, Offset(46, groundY - 7), 12, const Color(0xFFEF4444), const Color(0xFFFDE047));
    _drawGiftBox(canvas, Offset(56, groundY - 5.5), 10, const Color(0xFF7047EB), const Color(0xFFE9D5FF));

    _drawPineTree(canvas, Offset(size.width - 28, groundY), 0.85);
    _drawGiftBox(canvas, Offset(size.width - 45, groundY - 6), 10, const Color(0xFF10B981), const Color(0xFFFDE047));

    // 3. Falling snowflakes / festive particles
    final particleColor = theme.type == SeasonalThemeType.christmas
        ? (isDark ? Colors.white.withValues(alpha: 0.85) : const Color(0xFF60A5FA).withValues(alpha: 0.7))
        : theme.particleColor.withValues(alpha: isDark ? 0.85 : 0.75);
    final pPaint = Paint()..color = particleColor;
    const count = 18;
    for (var i = 0; i < count; i++) {
      final seed = i * 0.137;
      final px = ((i + 0.5) / count) * size.width + sin(progress * 2 * pi + seed * 12) * 5;
      final py = ((progress * 1.4 + seed) % 1.0) * (groundY - 4);
      if (theme.type == SeasonalThemeType.monsoon) {
        canvas.drawLine(Offset(px, py), Offset(px - 2, py + 7), pPaint..strokeWidth = 1.2);
      } else {
        canvas.drawCircle(Offset(px, py), (i % 3 == 0) ? 2.1 : 1.4, pPaint);
      }
    }

    // 4. Moving character sliding continuously LEFT -> RIGHT with natural bounce
    final travelX = -85 + (size.width + 170) * progress;
    final bounce = sin(progress * 2 * pi * 14).abs() * 3.0;
    final baseY = groundY - bounce;

    canvas.save();
    canvas.translate(travelX, baseY);

    if (theme.type == SeasonalThemeType.christmas) {
      _drawSantaAndSleigh(canvas, progress);
    } else if (theme.type == SeasonalThemeType.newYear) {
      _drawNewYear2027(canvas, progress);
    } else {
      _drawFestivalBadgeWalker(canvas, theme.emoji);
    }

    canvas.restore();
  }

  void _drawPineTree(Canvas canvas, Offset base, double scale) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.scale(scale);

    // Trunk
    canvas.drawRect(
      const Rect.fromLTWH(-2.5, -8, 5, 8),
      Paint()..color = const Color(0xFF78350F),
    );

    final treeColor = theme.type == SeasonalThemeType.christmas
        ? const Color(0xFF15803D)
        : theme.secondaryColor;
    final paint = Paint()..color = treeColor;

    // 3 layered triangles
    for (final tier in [
      [-14.0, -8.0, 14.0, -24.0],
      [-11.0, -18.0, 11.0, -33.0],
      [-8.0, -27.0, 8.0, -40.0],
    ]) {
      final path = Path()
        ..moveTo(tier[0], tier[1])
        ..lineTo(tier[2], tier[1])
        ..lineTo(0, tier[3])
        ..close();
      canvas.drawPath(path, paint);
    }

    // Top star
    canvas.drawCircle(const Offset(0, -42), 3.6, Paint()..color = const Color(0xFFFDE047));
    canvas.drawCircle(
      const Offset(0, -42),
      6.0,
      Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.28),
    );

    // Tiny ornaments
    canvas.drawCircle(const Offset(-4, -15), 1.4, Paint()..color = const Color(0xFFEF4444));
    canvas.drawCircle(const Offset(5, -13), 1.4, Paint()..color = const Color(0xFFFDE047));
    canvas.drawCircle(const Offset(-2, -25), 1.3, Paint()..color = const Color(0xFF60A5FA));

    canvas.restore();
  }

  void _drawGiftBox(Canvas canvas, Offset center, double size, Color boxColor, Color ribbonColor) {
    final rect = Rect.fromCenter(center: center, width: size, height: size);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(2)),
      Paint()..color = boxColor,
    );
    final rPaint = Paint()..color = ribbonColor;
    canvas.drawRect(Rect.fromCenter(center: center, width: 2.2, height: size), rPaint);
    canvas.drawRect(Rect.fromCenter(center: center, width: size, height: 2.2), rPaint);
  }

  void _drawSantaAndSleigh(Canvas canvas, double t) {
    final legSwing = sin(t * 2 * pi * 14) * 3.5;

    // ── Gift Sleigh behind Santa ───────────────────────────────────────────
    final sleighBody = Path()
      ..moveTo(-58, -18)
      ..lineTo(-22, -18)
      ..lineTo(-22, -6)
      ..quadraticBezierTo(-40, -3, -54, -8)
      ..close();
    canvas.drawPath(sleighBody, Paint()..color = const Color(0xFFDC2626));

    // Gold runner
    final runner = Path()
      ..moveTo(-60, -2)
      ..lineTo(-20, -2)
      ..quadraticBezierTo(-15, -2, -16, -7);
    canvas.drawPath(
      runner,
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    // Gifts stacked in sleigh
    _drawGiftBox(canvas, const Offset(-45, -23), 10, const Color(0xFF7047EB), const Color(0xFFFDE047));
    _drawGiftBox(canvas, const Offset(-34, -22), 9, const Color(0xFF10B981), Colors.white);

    // Rope connecting sleigh to Santa
    canvas.drawLine(
      const Offset(-22, -16),
      const Offset(-4, -20),
      Paint()
        ..color = const Color(0xFFB45309)
        ..strokeWidth = 1.4,
    );

    // ── Santa Claus walking on the right ───────────────────────────────────
    // Gift sack on back
    canvas.drawCircle(const Offset(-5, -25), 7.5, Paint()..color = const Color(0xFF92400E));

    // Animated boots / legs
    final bootPaint = Paint()..color = const Color(0xFF1F2937);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(-2 + legSwing, -7, 7, 6), const Radius.circular(2.5)),
      bootPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(4 - legSwing, -7, 7, 6), const Radius.circular(2.5)),
      bootPaint,
    );

    // Red coat body
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-4, -24, 16, 18), const Radius.circular(6)),
      Paint()..color = const Color(0xFFDC2626),
    );
    // Belt
    canvas.drawRect(const Rect.fromLTWH(-4, -14, 16, 3), Paint()..color = const Color(0xFF111827));
    canvas.drawRect(const Rect.fromLTWH(3, -14.5, 4, 4), Paint()..color = const Color(0xFFFBBF24));

    // Head
    canvas.drawCircle(const Offset(5, -29), 6.2, Paint()..color = const Color(0xFFFED7AA));
    // Beard
    canvas.drawCircle(const Offset(7, -26), 5.0, Paint()..color = Colors.white);

    // Santa Hat
    final hat = Path()
      ..moveTo(-1, -33)
      ..lineTo(10, -33)
      ..lineTo(1, -43)
      ..close();
    canvas.drawPath(hat, Paint()..color = const Color(0xFFDC2626));
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-2, -34, 14, 3.2), const Radius.circular(2)),
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(const Offset(0, -43), 2.5, Paint()..color = Colors.white);
  }

  void _drawNewYear2027(Canvas canvas, double t) {
    // Glowing purple-gold pill behind 2027
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-44, -36, 88, 30),
      const Radius.circular(15),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = const Color(0xFF4C1D95).withValues(alpha: 0.92),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = const Color(0xFFFDE047).withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Animated 2026 -> 2027 transition inside the glowing pill
    final show2027 = (t % 1.0) >= 0.35;
    final label = show2027 ? '✨ 2027 ✨' : '✨ 2026 ✨';
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w900,
          color: show2027 ? const Color(0xFFFDE047) : Colors.white,
          letterSpacing: 0.8,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -21 - tp.height / 2));

    // Animated firework dots above
    final dotPaint = Paint();
    for (int i = 0; i < 6; i++) {
      final angle = t * 2 * pi + i * (pi / 3);
      final r = 10.0 + sin(t * 2 * pi * 3).abs() * 6.0;
      dotPaint.color = (i % 2 == 0
              ? const Color(0xFFFDE047)
              : const Color(0xFFC084FC))
          .withValues(alpha: 0.85);
      canvas.drawCircle(
        Offset(cos(angle) * r, -44 + sin(angle) * r * 0.5),
        2.0,
        dotPaint,
      );
    }
  }

  void _drawFestivalBadgeWalker(Canvas canvas, String emoji) {
    final tp = TextPainter(
      text: TextSpan(text: emoji, style: const TextStyle(fontSize: 30)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height - 4));
  }

  @override
  bool shouldRepaint(covariant _FestivalScenePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.theme.type != theme.type ||
      oldDelegate.isDark != isDark;
}
