import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class EmployeeBreakTimer extends StatelessWidget {
  const EmployeeBreakTimer({
    required this.remaining,
    required this.accent,
    required this.time,
    required this.low,
    required this.duration,
    super.key,
  });

  final double remaining;
  final Color accent;
  final String time, duration;
  final bool low;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: SizedBox.square(
        dimension: 132,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: TweenAnimationBuilder<double>(
                duration: motionDuration(context, 320),
                tween: Tween(begin: remaining, end: remaining),
                curve: Curves.easeOut,
                builder: (_, value, _) => CircularProgressIndicator(
                  value: value,
                  strokeCap: StrokeCap.round,
                  strokeWidth: 6,
                  backgroundColor: accent.withValues(alpha: .15),
                  color: accent,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  time,
                  key: const ValueKey('break-timer'),
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  semanticsLabel: context.tr('Break remaining {duration}', {
                    'duration': duration,
                  }),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: low ? accent : null,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
