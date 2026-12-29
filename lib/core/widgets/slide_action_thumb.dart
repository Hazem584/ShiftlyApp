import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class SlideActionThumb extends StatelessWidget {
  const SlideActionThumb({
    required this.size,
    required this.busy,
    required this.accent,
    required this.icon,
    super.key,
  });

  final double size;
  final bool busy;
  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ink = accent.computeLuminance() > 0.179 ? Colors.black : Colors.white;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.24),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: AnimatedSwitcher(
        duration: motionDuration(context, 160),
        switchInCurve: Curves.easeOutBack,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: busy
            ? SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: ink),
              )
            : Icon(icon, key: ValueKey(icon), size: 23, color: ink),
      ),
    );
  }
}
