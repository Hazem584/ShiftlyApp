import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';

class DayGreeting extends StatelessWidget {
  const DayGreeting(this.data, {super.key});
  final EmployeeDashboardData data;
  @override
  Widget build(BuildContext context) {
    final hour = WorkspaceTime.inWorkspace(
      data.generatedAt,
      data.timezone,
    ).hour;
    final morning = hour < 12;
    final evening = hour >= 18;
    final active = data.attendance;
    final status = active == null
        ? (data.todayShift == null ? '' : 'Shift today')
        : active.clockedOutAt == null
        ? 'On shift'
        : 'Shift completed';
    final greeting = morning
        ? 'Morning, {name}'
        : evening
        ? 'Evening, {name}'
        : 'Afternoon, {name}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.tr(greeting, {'name': data.employee.fullName}),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        if (status.isNotEmpty)
          Row(
            children: [
              Icon(
                evening ? Icons.nightlight_outlined : Icons.wb_sunny_outlined,
                color: Theme.of(context).colorScheme.primary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr(status),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
