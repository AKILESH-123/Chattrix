import 'package:flutter/material.dart';

/// Theme-aware Chattrix brand logo widget.
/// Automatically switches between Dark Mode and Light Mode official logos
/// based on `Theme.of(context).brightness`.
class ChattrixLogo extends StatelessWidget {
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;

  const ChattrixLogo({
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.borderRadius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final assetPath = isDark
        ? 'assets/images/chattrix_logo_dark.jpg'
        : 'assets/images/chattrix_logo_light.jpg';

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: fit,
      ),
    );
  }
}
