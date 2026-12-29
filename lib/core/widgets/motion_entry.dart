import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

/// A single entrance. Rebuilding an existing card keeps its animation state.
class MotionEntry extends StatelessWidget {
  const MotionEntry({super.key, required this.child, this.order = 0});

  final Widget child;
  final int order;

  @override
  Widget build(BuildContext context) {
    final delay = order.clamp(0, 3) * 40;
    final duration = motionDuration(context, 220 + delay);
    if (duration == Duration.zero) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Interval(delay / (220 + delay), 1, curve: Curves.easeOutCubic),
      builder: (_, value, child) => Opacity(
        opacity: value,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 10),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
