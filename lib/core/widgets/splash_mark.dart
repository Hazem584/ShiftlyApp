import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/brand_logo.dart';
import 'package:shiftly/core/widgets/splash_painter.dart';

class SplashMark extends StatelessWidget {
  const SplashMark({required this.manager, required this.accent, super.key});
  final bool? manager;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final size = (MediaQuery.sizeOf(context).shortestSide * .68).clamp(
      120.0,
      260.0,
    );
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: still ? Duration.zero : const Duration(milliseconds: 760),
        curve: Curves.easeOutCubic,
        builder: (_, t, child) => CustomPaint(
          painter: SplashPainter(manager, accent, t),
          child: Center(
            child: Transform.scale(scale: .88 + .12 * t, child: child),
          ),
        ),
        child: BrandLogo(size: size * .39),
      ),
    );
  }
}
