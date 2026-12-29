import 'package:flutter/material.dart';

import 'motion_helpers.dart';

class UnreadBadge extends StatelessWidget {
  const UnreadBadge({required this.count, required this.child, super.key});
  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return child;
    final label = count > 99 ? '99+' : count.toString();
    final duration = motionDuration(context, 260);
    return Badge(
      label: TweenAnimationBuilder<double>(
        key: ValueKey(label),
        tween: Tween(begin: duration == Duration.zero ? 1 : .7, end: 1),
        duration: duration,
        curve: Curves.easeOutBack,
        builder: (_, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Text(label),
      ),
      child: child,
    );
  }
}
