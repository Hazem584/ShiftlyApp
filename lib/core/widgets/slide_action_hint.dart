import 'package:flutter/material.dart';

class SlideActionHint extends StatelessWidget {
  const SlideActionHint({
    required this.label,
    required this.accent,
    required this.progress,
    super.key,
  });

  final String label;
  final Color accent;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final bright = accent.computeLuminance() > 0.45;
    return Opacity(
      opacity: (1 - progress * 3).clamp(0.0, 1.0),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 58, end: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: bright ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              rtl
                  ? Icons.keyboard_double_arrow_left_rounded
                  : Icons.keyboard_double_arrow_right_rounded,
              color: accent,
            ),
          ],
        ),
      ),
    );
  }
}
