import 'package:flutter/material.dart';
import 'package:shiftly/core/utils/work_duration.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/breaks/application/shift_break_controller.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_break_card_body.dart';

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
    final seconds = running
        ? (breaks.remaining.inMilliseconds / 1000).ceil()
        : breaks.availableSeconds;
    final duration = workDuration((seconds / 60).ceil(), arabic: arabic);
    final time =
        '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';
    final low = running && seconds <= 300;
    final accent = low ? const Color(0xFFF59E0B) : theme.colorScheme.primary;
    return AnimatedContainer(
      duration: motionDuration(context, 260),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: running
            ? accent.withValues(alpha: 0.08)
            : theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: running
              ? accent.withValues(alpha: 0.45)
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: EmployeeBreakCardBody(
        breaks: breaks,
        enabled: enabled,
        onToggle: onToggle,
        accent: accent,
        low: low,
        duration: duration,
        time: time,
      ),
    );
  }
}
