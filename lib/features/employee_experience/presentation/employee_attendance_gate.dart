import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/widgets/dashboard_card_loading.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/models/attendance_status_summary.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/offline_punch_queue_banner.dart';

import 'employee_attendance_gate_actions.dart';
import 'employee_attendance_recovery_section.dart';
import 'employee_gate_heading.dart';
import 'employee_gate_surface.dart';

class EmployeeAttendanceGate extends StatelessWidget {
  const EmployeeAttendanceGate({
    required this.state,
    required this.timezone,
    super.key,
  });
  final FlexibleAttendanceState state;
  final String timezone;
  @override
  Widget build(BuildContext context) {
    if (state.loading && state.current == null) {
      return const DashboardCardLoading(kind: DashboardCardKind.attendance);
    }
    final summary = AttendanceStatusSummary.fromState(
      state,
      actionLocation: context.tr('in My Shifts'),
    );
    final recovery = state.recovery;
    final exceptions = state.eligibility?.dayExceptions ?? const [];
    final closed = exceptions.any((n) => n.kind == 'HOLIDAY');
    final dayOff = exceptions.any((n) => n.kind == 'DAY_OFF');
    final title = state.offlinePending > 0
        ? 'Attendance saved offline'
        : recovery != null
        ? 'Still confirming your check-in.'
        : closed
        ? 'Your workspace is closed today'
        : dayOff
        ? 'Today is your day off'
        : summary.title;
    final busy =
        state.submittingTemplateId != null ||
        state.clockingOut ||
        state.refreshing;
    return gateSurface(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          gateHeading(
            context.tr(title, summary.arguments),
            busy: busy,
            closed: closed || dayOff,
            recovering: recovery != null,
          ),
          const SizedBox(height: 10),
          Text(
            recovery != null && state.offlinePending > 0
                ? context.tr(
                    'Saved offline — will sync automatically when online.',
                  )
                : summary.occurrence?.canClockIn == true
                ? summary.occurrence!.template.name
                : context.tr(summary.message, summary.arguments),
            style: const TextStyle(color: EmployeeDesign.heroText),
          ),
          for (final notice in exceptions) ...[
            const SizedBox(height: 8),
            Text(
              '${notice.operationalDate} · ${notice.reason}',
              style: const TextStyle(color: EmployeeDesign.heroText),
            ),
          ],
          OfflinePunchQueueBanner(state: state),
          if (recovery != null && state.offlinePending == 0)
            EmployeeAttendanceRecoverySection(
              clientAttendanceId: recovery.clientAttendanceId,
              busy: busy,
            ),
          if (state.failure != null) ...[
            const SizedBox(height: 10),
            Text(
              context.tr(state.failure!.message),
              style: const TextStyle(color: EmployeeDesign.heroText),
            ),
          ],
          EmployeeAttendanceGateActions(
            state: state,
            summary: summary,
            timezone: timezone,
            busy: busy,
          ),
        ],
      ),
    );
  }
}
