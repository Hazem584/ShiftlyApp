import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class WeekTransition extends StatelessWidget {
  const WeekTransition({
    required this.month,
    required this.week,
    required this.onMove,
    required this.busy,
    required this.child,
    super.key,
  });
  final DateTime month;
  final int week;
  final ValueChanged<int> onMove;
  final bool busy;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: busy
          ? null
          : (details) {
              final speed = details.primaryVelocity ?? 0;
              if (speed.abs() > 160) onMove((speed < 0) != rtl ? 1 : -1);
            },
      child: TweenAnimationBuilder<double>(
        key: ValueKey((month, week)),
        tween: Tween(begin: 0, end: 1),
        duration: motionDuration(context, 270),
        curve: Curves.easeOutCubic,
        builder: (_, v, child) => FractionalTranslation(
          translation: Offset((rtl ? -1 : 1) * .06 * (1 - v), 0),
          child: Opacity(opacity: v, child: child),
        ),
        child: child,
      ),
    );
  }
}
