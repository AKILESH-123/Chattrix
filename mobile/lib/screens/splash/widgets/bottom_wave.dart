import 'package:flutter/material.dart';

/// Disabled placeholder widget so pages referencing BottomLavenderWaves
/// render a clean background with no bottom purple wave.
class BottomLavenderWaves extends StatelessWidget {
  final double animationOffset;

  const BottomLavenderWaves({
    super.key,
    this.animationOffset = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
