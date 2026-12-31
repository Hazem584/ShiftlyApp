import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:shiftly/features/employees/domain/entities/employee_attendance_filter.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_attendance_kpi_links.dart';

import 'live_dashboard.dart';

class ManagerFocus extends StatelessWidget {
  const ManagerFocus(this.data, {super.key});
  final ManagerDashboardData data;
  @override
  Widget build(BuildContext context) {
    final s = data.summary;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LiveDashboard(data.generatedAt, data.timezone),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              if (s.missedToday > 0)
                ActionChip(
                  avatar: Icon(Icons.person_off_outlined, color: colors.error),
                  label: Text(
                    context.tr('Review absences ({n})', {
                      'n': '${s.missedToday}',
                    }),
                  ),
                  onPressed: () => openManagerTeamFilter(
                    context,
                    EmployeeAttendanceFilter.absent,
                  ),
                ),
              if (s.lateToday > 0)
                ActionChip(
                  avatar: const Icon(Icons.more_time),
                  label: Text(
                    context.tr('Review delays ({n})', {'n': '${s.lateToday}'}),
                  ),
                  onPressed: () => openManagerTeamFilter(
                    context,
                    EmployeeAttendanceFilter.late,
                  ),
                ),
              if (s.pendingLeaveRequests > 0)
                ActionChip(
                  avatar: const Icon(Icons.event_note_outlined),
                  label: Text(
                    context.tr('Review leave ({n})', {
                      'n': '${s.pendingLeaveRequests}',
                    }),
                  ),
                  onPressed: () => context.push('/work?tab=leave'),
                ),
              ActionChip(
                avatar: const Icon(Icons.inbox_outlined),
                label: Text(context.tr('Approval center')),
                onPressed: () => context.push('/work?tab=tasks'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
