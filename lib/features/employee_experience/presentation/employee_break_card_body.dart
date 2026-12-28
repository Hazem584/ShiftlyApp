import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/busy_indicator.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/breaks/application/shift_break_controller.dart';

class EmployeeBreakCardBody extends StatelessWidget {
  const EmployeeBreakCardBody({
    super.key,
    required this.breaks,
    required this.enabled,
    required this.onToggle,
    required this.accent,
    required this.low,
    required this.duration,
    required this.time,
  });

  final ShiftBreakController breaks;
  final bool enabled, low;
  final VoidCallback onToggle;
  final Color accent;
  final String duration, time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final running = breaks.running, available = breaks.availableSeconds;
    final label = breaks.busy
        ? 'Updating…'
        : (running ? 'End break' : 'Start break');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.coffee_outlined, color: accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                running
                    ? context.tr('Break remaining')
                    : available == 0
                    ? context.tr('No break remaining')
                    : context.tr('Available break: {duration}', {
                        'duration': duration,
                      }),
                style: theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
        AnimatedSwitcher(
          duration: motionDuration(context, 220),
          child: running
              ? Text(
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
                )
              : const SizedBox.shrink(key: ValueKey('no-timer')),
        ),
        if (breaks.totalSeconds > 0) ...[
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (available / breaks.totalSeconds).clamp(0, 1),
            minHeight: 6,
            borderRadius: BorderRadius.circular(8),
            valueColor: AlwaysStoppedAnimation(accent),
            semanticsLabel: context.tr('Available break'),
          ),
        ],
        if (running || breaks.canStart || breaks.busy) ...[
          const SizedBox(height: 14),
          OutlinedButton.icon(
            key: const Key('employee-break-action'),
            onPressed: enabled && !breaks.busy ? onToggle : null,
            icon: breaks.busy
                ? const SizedBox.square(dimension: 18, child: BusyIndicator())
                : Icon(
                    running ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  ),
            label: Text(context.tr(label)),
          ),
        ],
      ],
    );
  }
}
