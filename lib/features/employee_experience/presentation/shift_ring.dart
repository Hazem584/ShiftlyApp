import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class ShiftRing extends StatelessWidget {
  const ShiftRing({
    required this.progress,
    required this.accent,
    required this.track,
    required this.status,
    required this.hours,
    super.key,
  });
  final double progress;
  final Color accent, track;
  final String status, hours;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox.square(
        dimension: 44,
        child: Stack(
          fit: StackFit.expand,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: motionDuration(context, 580),
              curve: Curves.easeOutCubic,
              builder: (_, value, _) => CircularProgressIndicator(
                value: value,
                color: accent,
                backgroundColor: track,
                strokeCap: StrokeCap.round,
                strokeWidth: 4,
              ),
            ),
            Center(
              child: FittedBox(
                child: Text(
                  '${(progress * 100).floor()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              status,
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            Text(
              hours,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    ],
  );
}
