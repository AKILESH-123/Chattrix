import 'package:flutter/material.dart';


/// Chattrix brand logo widget featuring:
/// - Rounded purple chat bubble container
/// - White inner chat bubble with 3 conversation dots
/// - Communicative accent rays around the top right
/// - Subtle 3D depth and soft shadows
class ChattrixLogo extends StatelessWidget {
  final double size;

  const ChattrixLogo({
    super.key,
    this.size = 88.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final assetPath = isDark
        ? 'assets/images/chattrix_logo_dark.jpg'
        : 'assets/images/chattrix_logo_light.jpg';

    return Semantics(
      label: 'Chattrix Brand Logo',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.24),
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
          return SizedBox(
            width: size * 1.3,
            height: size * 1.3,
            child: CustomPaint(
              size: Size(size * 1.3, size * 1.3),
              painter: _ChattrixLogoPainter(),
            ),
          );
        },
      ),
      ),
    );
  }
}

class _ChattrixLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.46, size.height * 0.54);
    final bubbleWidth = size.width * 0.65;
    final bubbleHeight = size.height * 0.62;

    // 1. Accent rays around upper right
    _drawAccentRays(canvas, center, bubbleWidth);

    // 2. Outer Chat Bubble with 3D Depth Shadow
    final bubbleRect = Rect.fromCenter(
      center: center,
      width: bubbleWidth,
      height: bubbleHeight,
    );

    // Soft colored drop shadow
    final shadowPaint = Paint()
      ..color = const Color(0x3D6C4DF6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    
    final shadowPath = _createBubblePath(
      bubbleRect.translate(0, 8),
      radius: bubbleWidth * 0.28,
      tailOffset: Offset(-bubbleWidth * 0.22, bubbleHeight * 0.42),
    );
    canvas.drawPath(shadowPath, shadowPaint);

    // Main purple gradient
    final bubblePath = _createBubblePath(
      bubbleRect,
      radius: bubbleWidth * 0.28,
      tailOffset: Offset(-bubbleWidth * 0.22, bubbleHeight * 0.42),
    );

    final purpleGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF7E62FF), // Primary Light
        Color(0xFF6C4DF6), // Primary Purple
        Color(0xFF5535E0), // Deep Purple
      ],
    ).createShader(bubbleRect);

    final bubblePaint = Paint()
      ..shader = purpleGradient
      ..style = PaintingStyle.fill;

    canvas.drawPath(bubblePath, bubblePaint);

    // Subtle 3D rim highlight on top
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawPath(bubblePath, highlightPaint);

    // 3. Inner White Chat Bubble
    final innerCenter = center.translate(0, -bubbleHeight * 0.03);
    final innerWidth = bubbleWidth * 0.58;
    final innerHeight = bubbleHeight * 0.52;
    final innerRect = Rect.fromCenter(
      center: innerCenter,
      width: innerWidth,
      height: innerHeight,
    );

    final innerPath = _createInnerBubblePath(
      innerRect,
      radius: innerWidth * 0.26,
      tailOffset: Offset(-innerWidth * 0.24, innerHeight * 0.38),
    );

    // Inner bubble shadow
    final innerShadowPaint = Paint()
      ..color = const Color(0x333F2B96)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(innerPath.shift(const Offset(0, 2)), innerShadowPaint);

    // Inner bubble fill
    final innerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawPath(innerPath, innerPaint);

    // 4. Three Conversation Dots inside the inner bubble
    final dotRadius = innerWidth * 0.058;
    final dotSpacing = dotRadius * 2.5;
    final dotsCenterY = innerCenter.dy - (innerHeight * 0.04);

    final dotPaint = Paint()
      ..color = const Color(0xFF6C4DF6)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(innerCenter.dx - dotSpacing, dotsCenterY), dotRadius, dotPaint);
    canvas.drawCircle(Offset(innerCenter.dx, dotsCenterY), dotRadius, dotPaint);
    canvas.drawCircle(Offset(innerCenter.dx + dotSpacing, dotsCenterY), dotRadius, dotPaint);
  }

  void _drawAccentRays(Canvas canvas, Offset center, double bubbleWidth) {
    final rayPaint = Paint()
      ..color = const Color(0xFF6C4DF6)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.6;

    // Ray 1: Top-Right Diagonal
    final ray1Start = Offset(center.dx + bubbleWidth * 0.44, center.dy - bubbleWidth * 0.44);
    final ray1End = Offset(center.dx + bubbleWidth * 0.60, center.dy - bubbleWidth * 0.60);
    canvas.drawLine(ray1Start, ray1End, rayPaint);

    // Ray 2: Top vertical-ish ray
    final ray2Start = Offset(center.dx + bubbleWidth * 0.24, center.dy - bubbleWidth * 0.56);
    final ray2End = Offset(center.dx + bubbleWidth * 0.32, center.dy - bubbleWidth * 0.74);
    canvas.drawLine(ray2Start, ray2End, rayPaint);

    // Ray 3: Right horizontal-ish ray
    final ray3Start = Offset(center.dx + bubbleWidth * 0.58, center.dy - bubbleWidth * 0.22);
    final ray3End = Offset(center.dx + bubbleWidth * 0.76, center.dy - bubbleWidth * 0.28);
    canvas.drawLine(ray3Start, ray3End, rayPaint);
  }

  Path _createBubblePath(Rect rect, {required double radius, required Offset tailOffset}) {
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final path = Path()..addRRect(rrect);

    // Add curved speech tail pointing down-left
    final tail = Path();
    final startX = rect.left + rect.width * 0.22;
    final startY = rect.bottom - radius * 0.5;
    final tipX = rect.left + tailOffset.dx * 0.5;
    final tipY = rect.bottom + tailOffset.dy * 0.6;
    final endX = rect.left + rect.width * 0.42;
    final endY = rect.bottom;

    tail.moveTo(startX, startY);
    tail.quadraticBezierTo(
      rect.left - 4,
      tipY * 0.95,
      tipX,
      tipY,
    );
    tail.quadraticBezierTo(
      startX + 8,
      tipY - 6,
      endX,
      endY,
    );
    tail.close();

    return Path.combine(PathOperation.union, path, tail);
  }

  Path _createInnerBubblePath(Rect rect, {required double radius, required Offset tailOffset}) {
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final path = Path()..addRRect(rrect);

    final tail = Path();
    final startX = rect.left + rect.width * 0.20;
    final startY = rect.bottom - radius * 0.4;
    final tipX = rect.left + tailOffset.dx * 0.4;
    final tipY = rect.bottom + tailOffset.dy * 0.65;
    final endX = rect.left + rect.width * 0.38;
    final endY = rect.bottom;

    tail.moveTo(startX, startY);
    tail.quadraticBezierTo(rect.left - 2, tipY * 0.9, tipX, tipY);
    tail.quadraticBezierTo(startX + 4, tipY - 4, endX, endY);
    tail.close();

    return Path.combine(PathOperation.union, path, tail);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
