import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/work_duration.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/breaks/application/shift_break_controller.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/flexible_attendance.dart';

import 'employee_break_card.dart';

class EmployeeBreakPanelContent extends StatelessWidget {
  const EmployeeBreakPanelContent({
    required this.breaks,
    required this.attendance,
    required this.timezone,
    required this.enabled,
    required this.onToggle,
    super.key,
  });

  final ShiftBreakController breaks;
  final FlexibleAttendance attendance;
  final String timezone;
  final bool enabled;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final running = breaks.running;

    final locale = Localizations.localeOf(context);
    final arabic = locale.languageCode == 'ar';
    final deduction = attendance.breakState?.lateDeductionMinutes ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmployeeBreakCard(breaks: breaks, enabled: enabled, onToggle: onToggle),
        if (breaks.reminderAt != null && !running)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              context.tr('Break at {time}', {
                'time': WorkspaceTime.time(
                  breaks.reminderAt!,
                  timezone,
                  locale: locale.toString(),
                ),
              }),
            ),
          ),
        if (deduction > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              context.tr('Break reduced by {time} for late arrival.', {
                'time': workDuration(deduction, arabic: arabic),
              }),
            ),
          ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            context.tr(
              'Breaks are recorded against your allowance. Unused break and overtime follow your workspace attendance rules.',
            ),
            style: TextStyle(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        if (running && !breaks.notificationScheduled)
          Text(
            context.tr(
              'Timer is running. Enable notifications to receive a background alert.',
            ),
          ),
        if (breaks.error != null)
          Text(
            context.tr(breaks.error!),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
