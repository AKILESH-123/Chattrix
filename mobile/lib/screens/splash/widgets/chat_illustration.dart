import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'floating_icon.dart';

/// Main 3D Messaging Illustration Widget:
/// - 3D Pedestal Stage
/// - Thin curved orbital communication ring
/// - Dual overlapping 3D chat bubbles (Front purple, back lavender)
/// - Typing indicators (3 dots)
/// - 4 Floating communication icons (Heart, Photo, Phone, Group) with micro-floating motion
class MainChatIllustration extends StatelessWidget {
  final double floatAnimationValue;

  const MainChatIllustration({
    super.key,
    this.floatAnimationValue = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Adapt dynamically to width/height
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;
        final targetSize = math.min(maxWidth, maxHeight > 0 ? maxHeight : maxWidth);
        final baseSize = math.min(340.0, targetSize * 0.95);

        return Center(
          child: SizedBox(
            width: baseSize,
            height: baseSize * 0.88,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // 1. 3D Pedestal Base & Curved Orbital Ring Custom Painted
                CustomPaint(
                  size: Size(baseSize, baseSize * 0.88),
                  painter: _StageAndOrbitPainter(),
                ),

                // 2. Back Chat Bubble (Light lavender / translucent with purple dots)
                Positioned(
                  left: baseSize * 0.42,
                  top: baseSize * 0.16 + (math.sin(floatAnimationValue * 2 * math.pi) * 3),
                  child: const _BackChatBubble(
                    width: 145,
                    height: 108,
                  ),
                ),

                // 3. Front Chat Bubble (Vibrant 3D Purple with white dots)
                Positioned(
                  left: baseSize * 0.18,
                  top: baseSize * 0.28 + (math.cos(floatAnimationValue * 2 * math.pi) * 3),
                  child: const _FrontChatBubble(
                    width: 155,
                    height: 114,
                  ),
                ),

                // 4. Floating Communication Icon: Photo / Gallery (Top-Left)
                Positioned(
                  left: baseSize * 0.10,
                  top: baseSize * 0.15 + (math.sin((floatAnimationValue + 0.1) * 2 * math.pi) * 5),
                  child: const FloatingCommunicationIcon(
                    icon: Icons.image_rounded,
                    iconColor: Color(0xFF8B5CF6),
                    angle: -0.14,
                    size: 44,
                    iconSize: 22,
                  ),
                ),

                // 5. Floating Communication Icon: Heart (Mid-Left)
                Positioned(
                  left: baseSize * 0.02,
                  top: baseSize * 0.38 + (math.cos((floatAnimationValue + 0.4) * 2 * math.pi) * 6),
                  child: const FloatingCommunicationIcon(
                    icon: Icons.favorite_rounded,
                    iconColor: Color(0xFFF43F5E), // Warm rose pink
                    angle: 0.12,
                    size: 42,
                    iconSize: 20,
                  ),
                ),

                // 6. Floating Communication Icon: Phone Call (Top-Right)
                Positioned(
                  right: baseSize * 0.12,
                  top: baseSize * 0.08 + (math.sin((floatAnimationValue + 0.6) * 2 * math.pi) * 5),
                  child: const FloatingCommunicationIcon(
                    icon: Icons.phone_rounded,
                    iconColor: Color(0xFF7C3AED),
                    angle: 0.16,
                    size: 44,
                    iconSize: 22,
                  ),
                ),

                // 7. Floating Communication Icon: Group / Community (Bottom-Right)
                Positioned(
                  right: baseSize * 0.04,
                  top: baseSize * 0.40 + (math.cos((floatAnimationValue + 0.8) * 2 * math.pi) * 6),
                  child: const FloatingCommunicationIcon(
                    icon: Icons.people_alt_rounded,
                    iconColor: Color(0xFF6C4DF6),
                    angle: -0.10,
                    size: 44,
                    iconSize: 22,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Custom painter rendering the 3D rounded pedestal disk and thin curved orbit ring
class _StageAndOrbitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Center of the stage
    final stageCenter = Offset(w * 0.48, h * 0.72);
    final stageRadiusX = w * 0.38;
    final stageRadiusY = h * 0.13;

    // A. Soft Drop Shadow under pedestal
    final groundShadowPaint = Paint()
      ..color = const Color(0x286C4DF6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
    canvas.drawOval(
      Rect.fromCenter(
        center: stageCenter.translate(0, 16),
        width: stageRadiusX * 2.1,
        height: stageRadiusY * 2.0,
      ),
      groundShadowPaint,
    );

    // B. Thin Curved Orbital Ring (Behind and around bubbles)
    final orbitPaint = Paint()
      ..color = const Color(0xFFB49EFF).withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final orbitRect = Rect.fromCenter(
      center: stageCenter.translate(0, -h * 0.16),
      width: w * 0.86,
      height: h * 0.52,
    );
    canvas.drawOval(orbitRect, orbitPaint);

    // C. 3D Pedestal Cylinder Thickness
    final cylinderHeight = 16.0;
    final cylinderPath = Path();
    cylinderPath.moveTo(stageCenter.dx - stageRadiusX, stageCenter.dy);
    cylinderPath.lineTo(stageCenter.dx - stageRadiusX, stageCenter.dy + cylinderHeight);
    cylinderPath.arcToPoint(
      Offset(stageCenter.dx + stageRadiusX, stageCenter.dy + cylinderHeight),
      radius: Radius.elliptical(stageRadiusX, stageRadiusY),
      clockwise: false,
    );
    cylinderPath.lineTo(stageCenter.dx + stageRadiusX, stageCenter.dy);
    cylinderPath.arcToPoint(
      Offset(stageCenter.dx - stageRadiusX, stageCenter.dy),
      radius: Radius.elliptical(stageRadiusX, stageRadiusY),
      clockwise: true,
    );
    cylinderPath.close();

    final cylinderPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFE2D6FF),
          Color(0xFFCCB6FE),
        ],
      ).createShader(Rect.fromLTWH(
        stageCenter.dx - stageRadiusX,
        stageCenter.dy,
        stageRadiusX * 2,
        cylinderHeight + 10,
      ))
      ..style = PaintingStyle.fill;
    canvas.drawPath(cylinderPath, cylinderPaint);

    // D. Pedestal Top Ellipse
    final topEllipseRect = Rect.fromCenter(
      center: stageCenter,
      width: stageRadiusX * 2,
      height: stageRadiusY * 2,
    );

    final topEllipsePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFF9F6FF),
          Color(0xFFEFE8FF),
          Color(0xFFE2D6FF),
        ],
      ).createShader(topEllipseRect)
      ..style = PaintingStyle.fill;
    canvas.drawOval(topEllipseRect, topEllipsePaint);

    // Pedestal Top Rim Highlight
    final rimPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawOval(topEllipseRect, rimPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Back light-lavender chat bubble with soft purple typing dots
class _BackChatBubble extends StatelessWidget {
  final double width;
  final double height;

  const _BackChatBubble({
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _BackBubblePainter(),
      ),
    );
  }
}

class _BackBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width * 0.94, size.height * 0.82);

    // Soft colored 3D shadow
    final shadowPaint = Paint()
      ..color = const Color(0x286C4DF6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);
    final shadowPath = _buildBubblePath(rect.translate(0, 8), isTailRight: true);
    canvas.drawPath(shadowPath, shadowPaint);

    // Main Bubble body
    final path = _buildBubblePath(rect, isTailRight: true);
    final gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFFFFFFF),
        Color(0xFFF7F3FF),
        Color(0xFFEFE8FF),
      ],
    ).createShader(rect);

    final fillPaint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Subtle edge highlight
    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(path, borderPaint);

    // Three Purple Dots
    final dotRadius = 4.8;
    final dotSpacing = 13.0;
    final dotsCenter = Offset(rect.center.dx + 4, rect.center.dy - 2);

    final dotPaint = Paint()
      ..color = const Color(0xFF9070F8)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(dotsCenter.dx - dotSpacing, dotsCenter.dy), dotRadius, dotPaint);
    canvas.drawCircle(Offset(dotsCenter.dx, dotsCenter.dy), dotRadius, dotPaint);
    canvas.drawCircle(Offset(dotsCenter.dx + dotSpacing, dotsCenter.dy), dotRadius, dotPaint);
  }

  Path _buildBubblePath(Rect rect, {required bool isTailRight}) {
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(22));
    final path = Path()..addRRect(rrect);

    final tail = Path();
    if (isTailRight) {
      final startX = rect.right - 28;
      final startY = rect.bottom - 4;
      final tipX = rect.right - 14;
      final tipY = rect.bottom + 18;
      final endX = rect.right - 6;
      final endY = rect.bottom - 6;

      tail.moveTo(startX, startY);
      tail.quadraticBezierTo(startX + 4, tipY * 0.95, tipX, tipY);
      tail.quadraticBezierTo(endX - 2, tipY - 4, endX, endY);
    }
    tail.close();

    return Path.combine(PathOperation.union, path, tail);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Front 3D Purple Chat Bubble with white 3-dot typing indicator
class _FrontChatBubble extends StatelessWidget {
  final double width;
  final double height;

  const _FrontChatBubble({
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _FrontBubblePainter(),
      ),
    );
  }
}

class _FrontBubblePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width * 0.92, size.height * 0.82);

    // Deep purple 3D elevation shadow
    final shadowPaint = Paint()
      ..color = const Color(0x4D5A3CD6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    final shadowPath = _buildBubblePath(rect.translate(0, 10));
    canvas.drawPath(shadowPath, shadowPaint);

    // Bubble Fill Gradient
    final path = _buildBubblePath(rect);
    final gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF8669FF), // Top light violet
        Color(0xFF6C4DF6), // Primary brand purple
        Color(0xFF5032D6), // Deep rich 3D base
      ],
      stops: [0.0, 0.45, 1.0],
    ).createShader(rect);

    final fillPaint = Paint()
      ..shader = gradient
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Inner rim light highlight for 3D realism
    final rimPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawPath(path, rimPaint);

    // Three White Typing Dots
    final dotRadius = 6.2;
    final dotSpacing = 16.0;
    final dotsCenter = Offset(rect.center.dx - 2, rect.center.dy - 3);

    final dotShadowPaint = Paint()
      ..color = const Color(0x33000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    final dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (int i = -1; i <= 1; i++) {
      final center = Offset(dotsCenter.dx + (i * dotSpacing), dotsCenter.dy);
      // Soft dot shadow
      canvas.drawCircle(center.translate(0, 1.5), dotRadius, dotShadowPaint);
      // Dot
      canvas.drawCircle(center, dotRadius, dotPaint);
    }
  }

  Path _buildBubblePath(Rect rect) {
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(24));
    final path = Path()..addRRect(rrect);

    final tail = Path();
    final startX = rect.left + 16;
    final startY = rect.bottom - 6;
    final tipX = rect.left + 6;
    final tipY = rect.bottom + 20;
    final endX = rect.left + 34;
    final endY = rect.bottom - 2;

    tail.moveTo(startX, startY);
    tail.quadraticBezierTo(rect.left + 2, tipY * 0.95, tipX, tipY);
    tail.quadraticBezierTo(tipX + 12, tipY - 4, endX, endY);
    tail.close();

    return Path.combine(PathOperation.union, path, tail);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
