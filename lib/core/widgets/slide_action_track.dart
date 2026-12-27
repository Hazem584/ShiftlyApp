import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/slide_action_button.dart';
import 'package:shiftly/core/widgets/slide_action_hint.dart';
import 'package:shiftly/core/widgets/slide_action_thumb.dart';

class SlideActionTrack extends StatelessWidget {
  const SlideActionTrack({
    required this.action,
    required this.progress,
    required this.ready,
    super.key,
  });

  static const height = 58.0;
  final SlideActionButton action;
  final double progress;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final enabled = action.busy || action.onConfirmed != null;
    final accent = enabled
        ? action.accentColor ?? colors.primary
        : colors.outline;

    final bright = accent.computeLuminance() > 0.45;
    final base = bright ? const Color(0xFF141B36) : Colors.white;
    return Container(
      height: height,
      decoration: ShapeDecoration(
        color: Color.alphaBlend(accent.withValues(alpha: 0.09), base),
        shape: StadiumBorder(
          side: BorderSide(color: accent.withValues(alpha: 0.35)),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: progress,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [
                    accent.withValues(alpha: 0.08),
                    accent.withValues(alpha: 0.42),
                  ],
                ),
                borderRadius: BorderRadius.circular(height / 2),
              ),
            ),
          ),
          if (!action.busy)
            SlideActionHint(
              label: action.label,
              accent: accent,
              progress: progress,
            ),
          Padding(
            padding: const EdgeInsets.all(4),
            child: Align(
              alignment: AlignmentDirectional(2 * progress - 1, 0),
              child: SlideActionThumb(
                size: height - 10,
                busy: action.busy,
                accent: accent,
                icon: ready ? Icons.check_rounded : action.icon,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
