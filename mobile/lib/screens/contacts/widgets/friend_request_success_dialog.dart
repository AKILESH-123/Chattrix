import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/theme/app_theme.dart';

enum ContactDialogType {
  sent,
  accepted,
  rejected,
  cancelled,
}

/// A premium, animated success dialog shown when a contact/friend request is
/// created, accepted, rejected, or cancelled.
class FriendRequestSuccessDialog extends StatefulWidget {
  final ContactDialogType type;
  final String title;
  final String message;
  final String buttonText;
  final VoidCallback? onOkay;
  final String? secondaryButtonText;
  final VoidCallback? onSecondary;

  const FriendRequestSuccessDialog({
    super.key,
    this.type = ContactDialogType.sent,
    this.title = 'Request Sent!',
    this.message = 'Your friend request has been sent\nsuccessfully.',
    this.buttonText = 'Okay',
    this.onOkay,
    this.secondaryButtonText,
    this.onSecondary,
  });

  @override
  State<FriendRequestSuccessDialog> createState() =>
      _FriendRequestSuccessDialogState();
}

class _FriendRequestSuccessDialogState extends State<FriendRequestSuccessDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _particleAnimation;
  bool _isButtonPressed = false;
  bool _isSecondaryPressed = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.elasticOut,
    );

    _particleAnimation = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.2, 1.0, curve: Curves.easeOutBack),
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _handlePrimaryTap() {
    Navigator.of(context, rootNavigator: true).pop();
    widget.onOkay?.call();
  }

  void _handleSecondaryTap() {
    Navigator.of(context, rootNavigator: true).pop();
    widget.onSecondary?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;

    // Responsive width between 280 and 350
    final dialogWidth = (screenWidth * 0.82).clamp(280.0, 350.0);

    final dialogBg = isDark ? AppTheme.darkCard : AppTheme.surfaceLight;
    final borderColor = isDark ? AppTheme.dividerDark : AppTheme.lightPurple;
    final headingColor = isDark ? AppTheme.textMainDark : AppTheme.textMainLight;
    final descriptionColor =
        isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight;

    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Center(
          child: Container(
            width: dialogWidth,
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            decoration: BoxDecoration(
              color: dialogBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: borderColor,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark
                      ? Colors.black.withValues(alpha: 0.55)
                      : AppTheme.primaryPurple.withValues(alpha: 0.12),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Illustration with particles and gentle bounce
                  _buildIllustration(isDark),

                  const SizedBox(height: 18),

                  // Heading
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: headingColor,
                      letterSpacing: -0.3,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Description
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w400,
                        color: descriptionColor,
                        height: 1.45,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Primary and optional Secondary Action Buttons
                  _buildActionButtons(isDark),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration(bool isDark) {
    // Determine colors & icon based on dialog type
    final Color haloColor;
    final Color haloBorder;
    final Color glowColor;
    final List<Color> gradientColors;
    final IconData iconData;
    final double iconSize;
    final EdgeInsets iconPadding;
    final List<Color> particleColors;

    switch (widget.type) {
      case ContactDialogType.accepted:
        haloColor = isDark ? const Color(0xFF112920) : const Color(0xFFECFDF5);
        haloBorder = isDark ? const Color(0xFF1D4737) : const Color(0xFFA7F3D0);
        glowColor = const Color(0xFF10B981);
        gradientColors = const [Color(0xFF10B981), Color(0xFF059669)];
        iconData = Icons.check_rounded;
        iconSize = 28;
        iconPadding = EdgeInsets.zero;
        particleColors = const [
          Color(0xFF34D399),
          Color(0xFF10B981),
          Color(0xFF6C4DF6),
          Color(0xFF059669),
          Color(0xFF86EFAC),
          Color(0xFF7C5CFF),
        ];
        break;

      case ContactDialogType.rejected:
        haloColor = isDark ? const Color(0xFF2E171A) : const Color(0xFFFEF2F2);
        haloBorder = isDark ? const Color(0xFF4C1D24) : const Color(0xFFFECACA);
        glowColor = const Color(0xFFEF4444);
        gradientColors = const [Color(0xFFF87171), Color(0xFFEF4444)];
        iconData = Icons.close_rounded;
        iconSize = 28;
        iconPadding = EdgeInsets.zero;
        particleColors = const [
          Color(0xFFFCA5A5),
          Color(0xFFEF4444),
          Color(0xFF7C5CFF),
          Color(0xFFDC2626),
          Color(0xFFF87171),
          Color(0xFFEDE7FF),
        ];
        break;

      case ContactDialogType.cancelled:
        haloColor = isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
        haloBorder = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
        glowColor = const Color(0xFF64748B);
        gradientColors = const [Color(0xFF94A3B8), Color(0xFF64748B)];
        iconData = Icons.remove_circle_outline_rounded;
        iconSize = 26;
        iconPadding = EdgeInsets.zero;
        particleColors = const [
          Color(0xFFCBD5E1),
          Color(0xFF94A3B8),
          Color(0xFF7C5CFF),
          Color(0xFF64748B),
          Color(0xFFE2E8F0),
          Color(0xFF9B82FF),
        ];
        break;

      case ContactDialogType.sent:
        haloColor = isDark ? const Color(0xFF231D42) : const Color(0xFFF2EDFF);
        haloBorder = isDark ? const Color(0xFF382B6B) : const Color(0xFFE2D8FF);
        glowColor = AppTheme.primaryPurple;
        gradientColors = const [Color(0xFF7C5CFF), Color(0xFF6C4DF6)];
        iconData = Icons.send_rounded;
        iconSize = 24;
        iconPadding = const EdgeInsets.only(right: 2, top: 1);
        particleColors = const [
          Color(0xFF9B82FF),
          Color(0xFF7C5CFF),
          Color(0xFF6C4DF6),
          Color(0xFF8B6FFC),
          Color(0xFF7C5CFF),
          Color(0xFFA78BFA),
        ];
        break;
    }

    return SizedBox(
      width: 110,
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Decorative particles scaling in
          ScaleTransition(
            scale: _particleAnimation,
            child: Stack(
              children: [
                Positioned(
                  top: 14,
                  left: 14,
                  child: _ParticleDot(
                    size: 5,
                    color: particleColors[0],
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 18,
                  child: _SparkleShape(
                    size: 9,
                    color: particleColors[1],
                  ),
                ),
                Positioned(
                  top: 50,
                  left: 6,
                  child: _SparkleShape(
                    size: 8,
                    color: particleColors[2],
                  ),
                ),
                Positioned(
                  top: 48,
                  right: 6,
                  child: _ParticleDiamond(
                    size: 7,
                    color: particleColors[3],
                  ),
                ),
                Positioned(
                  bottom: 12,
                  left: 18,
                  child: _ParticleDiamond(
                    size: 6,
                    color: particleColors[4],
                  ),
                ),
                Positioned(
                  bottom: 14,
                  right: 14,
                  child: _ParticleDot(
                    size: 5,
                    color: particleColors[5],
                  ),
                ),
              ],
            ),
          ),

          // Outer glowing halo
          ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: haloColor,
                border: Border.all(
                  color: haloBorder,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: glowColor.withValues(
                      alpha: isDark ? 0.3 : 0.18,
                    ),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Center(
                // Inner circle with icon
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: gradientColors,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: glowColor.withValues(alpha: 0.4),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Padding(
                      padding: iconPadding,
                      child: Icon(
                        iconData,
                        color: Colors.white,
                        size: iconSize,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isDark) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Primary Button
        GestureDetector(
          onTapDown: (_) => setState(() => _isButtonPressed = true),
          onTapUp: (_) {
            setState(() => _isButtonPressed = false);
            _handlePrimaryTap();
          },
          onTapCancel: () => setState(() => _isButtonPressed = false),
          child: AnimatedScale(
            scale: _isButtonPressed ? 0.97 : 1.0,
            duration: const Duration(milliseconds: 120),
            child: Container(
              width: double.infinity,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF7C5CFF),
                    Color(0xFF6C4DF6),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C4DF6).withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  widget.buttonText,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ),
          ),
        ),

        // Optional Secondary Button (e.g. "Done" when accepting and primary is "Message Now")
        if (widget.secondaryButtonText != null) ...[
          const SizedBox(height: 10),
          GestureDetector(
            onTapDown: (_) => setState(() => _isSecondaryPressed = true),
            onTapUp: (_) {
              setState(() => _isSecondaryPressed = false);
              _handleSecondaryTap();
            },
            onTapCancel: () => setState(() => _isSecondaryPressed = false),
            child: AnimatedScale(
              scale: _isSecondaryPressed ? 0.97 : 1.0,
              duration: const Duration(milliseconds: 120),
              child: Container(
                width: double.infinity,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(21),
                  color: isDark ? const Color(0xFF1E2433) : const Color(0xFFF7F4FF),
                  border: Border.all(
                    color: isDark ? const Color(0xFF293244) : const Color(0xFFEDE7FF),
                  ),
                ),
                child: Center(
                  child: Text(
                    widget.secondaryButtonText!,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? const Color(0xFFA7B0C0) : const Color(0xFF6B7280),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Helper function to display the premium Friend Request Sent dialog
Future<void> showFriendRequestSuccessDialog({
  required BuildContext context,
  String title = 'Request Sent!',
  String message = 'Your friend request has been sent\nsuccessfully.',
  String buttonText = 'Okay',
  VoidCallback? onOkay,
}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withValues(alpha: 0.38),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (dialogContext, anim1, anim2) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: FriendRequestSuccessDialog(
          type: ContactDialogType.sent,
          title: title,
          message: message,
          buttonText: buttonText,
          onOkay: onOkay,
        ),
      );
    },
    transitionBuilder: (dialogContext, anim1, anim2, child) {
      final curved = CurvedAnimation(
        parent: anim1,
        curve: Curves.easeOutBack,
      );
      final fade = CurvedAnimation(
        parent: anim1,
        curve: Curves.easeOut,
      );
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Helper function to display the premium Request Accepted dialog
Future<void> showContactRequestAcceptedDialog({
  required BuildContext context,
  String? name,
  VoidCallback? onMessage,
  VoidCallback? onOkay,
}) {
  final displayName =
      (name != null && name.trim().isNotEmpty) ? name.trim() : 'your contact';
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withValues(alpha: 0.38),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (dialogContext, anim1, anim2) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: FriendRequestSuccessDialog(
          type: ContactDialogType.accepted,
          title: 'Request Accepted!',
          message: 'You and $displayName are now connected.\nYou can start chatting right away.',
          buttonText: onMessage != null ? 'Message Now' : 'Okay',
          onOkay: onMessage ?? onOkay,
          secondaryButtonText: onMessage != null ? 'Done' : null,
          onSecondary: onOkay,
        ),
      );
    },
    transitionBuilder: (dialogContext, anim1, anim2, child) {
      final curved = CurvedAnimation(
        parent: anim1,
        curve: Curves.easeOutBack,
      );
      final fade = CurvedAnimation(
        parent: anim1,
        curve: Curves.easeOut,
      );
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Helper function to display the premium Request Declined dialog
Future<void> showContactRequestRejectedDialog({
  required BuildContext context,
  String? name,
  VoidCallback? onOkay,
}) {
  final displayName =
      (name != null && name.trim().isNotEmpty) ? name.trim() : 'this user';
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withValues(alpha: 0.38),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (dialogContext, anim1, anim2) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: FriendRequestSuccessDialog(
          type: ContactDialogType.rejected,
          title: 'Request Declined',
          message: 'The contact request from $displayName\nhas been declined.',
          buttonText: 'Okay',
          onOkay: onOkay,
        ),
      );
    },
    transitionBuilder: (dialogContext, anim1, anim2, child) {
      final curved = CurvedAnimation(
        parent: anim1,
        curve: Curves.easeOutBack,
      );
      final fade = CurvedAnimation(
        parent: anim1,
        curve: Curves.easeOut,
      );
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Helper function to display the premium Request Cancelled dialog
Future<void> showContactRequestCancelledDialog({
  required BuildContext context,
  String? name,
  VoidCallback? onOkay,
}) {
  final displayName =
      (name != null && name.trim().isNotEmpty) ? name.trim() : 'this user';
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black.withValues(alpha: 0.38),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (dialogContext, anim1, anim2) {
      return BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: FriendRequestSuccessDialog(
          type: ContactDialogType.cancelled,
          title: 'Request Cancelled',
          message: 'Your friend request to $displayName\nhas been cancelled.',
          buttonText: 'Okay',
          onOkay: onOkay,
        ),
      );
    },
    transitionBuilder: (dialogContext, anim1, anim2, child) {
      final curved = CurvedAnimation(
        parent: anim1,
        curve: Curves.easeOutBack,
      );
      final fade = CurvedAnimation(
        parent: anim1,
        curve: Curves.easeOut,
      );
      return FadeTransition(
        opacity: fade,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Small circular particle dot
class _ParticleDot extends StatelessWidget {
  final double size;
  final Color color;

  const _ParticleDot({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Small diamond particle
class _ParticleDiamond extends StatelessWidget {
  final double size;
  final Color color;

  const _ParticleDiamond({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.785398, // 45 degrees
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(1.5),
        ),
      ),
    );
  }
}

/// 4-pointed sparkle shape (✦)
class _SparkleShape extends StatelessWidget {
  final double size;
  final Color color;

  const _SparkleShape({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SparklePainter(color: color),
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  final Color color;

  _SparklePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    path.moveTo(cx, 0);
    path.quadraticBezierTo(cx, cy, w, cy);
    path.quadraticBezierTo(cx, cy, cx, h);
    path.quadraticBezierTo(cx, cy, 0, cy);
    path.quadraticBezierTo(cx, cy, cx, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.color != color;
}
