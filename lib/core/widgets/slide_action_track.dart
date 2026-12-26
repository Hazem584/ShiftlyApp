import 'package:flutter/material.dart';

class SlideActionTrack extends StatelessWidget {
  const SlideActionTrack({
    super.key,
    required this.label,
    required this.accent,
    required this.enabled,
    required this.rtl,
    required this.progress,
    required this.fillWidth,
  });

  final String label;
  final Color accent;
  final bool enabled, rtl;
  final double progress, fillWidth;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Stack(
      alignment: Alignment.center,
      children: [
        PositionedDirectional(
          start: 0,
          top: 0,
          bottom: 0,
          width: fillWidth,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(28),
            ),
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: enabled ? accent : colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (enabled)
          PositionedDirectional(
            end: 14,
            child: Opacity(
              opacity: (1 - progress).clamp(0.0, 1.0),
              child: Icon(
                rtl
                    ? Icons.keyboard_double_arrow_left_rounded
                    : Icons.keyboard_double_arrow_right_rounded,
                size: 20,
                color: accent.withValues(alpha: 0.7),
              ),
            ),
          ),
      ],
    );
  }
}
