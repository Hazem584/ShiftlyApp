import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/utils/work_duration.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/core/widgets/success_mark.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/flexible_attendance.dart';

class EmployeeCompletedShiftBody extends StatelessWidget {
  const EmployeeCompletedShiftBody({
    required this.attendance,
    required this.timezone,
    super.key,
  });

  final FlexibleAttendance attendance;
  final String timezone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    String time(DateTime? value) =>
        WorkspaceTime.time(value, timezone, locale: locale.toString());
    final worked = workDurationWithOvertime(
      attendance.netWorkedMinutes ?? attendance.workedMinutes ?? 0,
      attendance.overtimeMinutes,
      arabic: locale.languageCode == 'ar',
    );
    final approved = attendance.reviewStatus == 'APPROVED';
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? EmployeeDesign.heroDark
            : EmployeeDesign.hero,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          const SuccessMark(),
          const SizedBox(height: 16),
          Semantics(
            liveRegion: true,
            child: Text(
              context.tr('You’re all done.'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 20),
          MotionEntry(
            order: 1,
            child: Text(
              '${time(attendance.clockInAt)} → ${time(attendance.clockOutAt)}',
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: const TextStyle(color: EmployeeDesign.heroText),
            ),
          ),
          const SizedBox(height: 8),
          MotionEntry(
            order: 2,
            child: Text(
              worked,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                color: EmployeeDesign.mint,
              ),
            ),
          ),
          const Divider(height: 32, color: Color(0xFF414966)),
          MotionEntry(
            order: 3,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              children: [
                Icon(
                  approved ? Icons.verified_outlined : Icons.schedule_rounded,
                  color: EmployeeDesign.heroText,
                  size: 20,
                ),
                Text(
                  context.tr(approved ? 'Approved' : 'Pending review'),
                  style: const TextStyle(color: EmployeeDesign.heroText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
