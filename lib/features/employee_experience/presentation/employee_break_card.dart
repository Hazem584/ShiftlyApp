import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/work_duration.dart';
import 'package:shiftly/core/widgets/busy_indicator.dart';
import 'package:shiftly/features/breaks/application/shift_break_controller.dart';

class EmployeeBreakCard extends StatelessWidget {
  const EmployeeBreakCard({
    required this.breaks,
    required this.enabled,
    required this.onToggle,
    super.key,
  });
  final ShiftBreakController breaks;
  final bool enabled;
  final VoidCallback onToggle;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final running = breaks.running;
    final available = breaks.availableSeconds;
    final seconds = running
        ? (breaks.remaining.inMilliseconds / 1000).ceil()
        : available;
    final duration = workDuration((seconds / 60).ceil(), arabic: arabic);
    final time =
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
    final icon = running ? Icons.play_arrow_rounded : Icons.pause_rounded;
    final label = running ? 'End break' : 'Start break';
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.coffee_outlined, color: theme.colorScheme.primary),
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
            if (running)
              Text(
                time,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.center,
                semanticsLabel: context.tr('Break remaining {duration}', {
                  'duration': duration,
                }),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            if (breaks.totalSeconds > 0) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (available / breaks.totalSeconds).clamp(0, 1),
                minHeight: 6,
                borderRadius: BorderRadius.circular(8),
                semanticsLabel: context.tr('Available break'),
              ),
            ],
            if (running || breaks.canStart || breaks.busy) ...[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                key: const Key('employee-break-action'),
                onPressed: enabled && !breaks.busy ? onToggle : null,
                icon: breaks.busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: BusyIndicator(),
                      )
                    : Icon(icon),
                label: Text(context.tr(breaks.busy ? 'Updating…' : label)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
