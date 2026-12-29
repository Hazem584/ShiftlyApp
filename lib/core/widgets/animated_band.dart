import 'package:flutter/material.dart';

import 'motion_helpers.dart';

class AnimatedBand extends StatelessWidget {
  const AnimatedBand(this.segments, {required this.track, super.key});
  final List<(double, Color)> segments;
  final Color track;

  @override
  Widget build(BuildContext context) {
    // Animate cumulative edges so adjacent segments always meet.
    var edge = 0.0;
    final layers = <Widget>[];
    final duration = motionDuration(context, 420);
    for (final (fraction, color) in segments) {
      edge = (edge + fraction).clamp(0.0, 1.0);
      layers.add(
        TweenAnimationBuilder<double>(
          tween: Tween(begin: duration == Duration.zero ? edge : 0, end: edge),
          duration: duration,
          curve: Curves.easeOutCubic,
          builder: (_, width, child) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: width,
            child: child,
          ),
          child: ColoredBox(color: color),
        ),
      );
    }
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ColoredBox(
          color: track,
          child: SizedBox(
            height: 8,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: layers.reversed.toList(),
            ),
          ),
        ),
      ),
    );
  }
}
