import 'package:flutter/material.dart';

import 'motion_helpers.dart';

class TabEntrance extends StatelessWidget {
  const TabEntrance({required this.index, required this.child, super.key});
  final int index;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: index.toDouble(), end: index.toDouble()),
    duration: motionDuration(context, 210),
    curve: Curves.easeOutCubic,
    builder: (_, position, child) {
      final delta = (position - index).clamp(-1.0, 1.0);
      return FractionalTranslation(
        translation: Offset(
          delta *
              (Directionality.of(context) == TextDirection.rtl ? .035 : -.035),
          0,
        ),
        child: Opacity(opacity: 1 - .16 * delta.abs(), child: child),
      );
    },
    child: child,
  );
}
