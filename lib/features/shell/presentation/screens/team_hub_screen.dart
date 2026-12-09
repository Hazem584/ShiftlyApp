import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/widgets/hub_section_frame.dart';
import 'package:shiftly/core/widgets/hub_section_navigation.dart';
import 'package:shiftly/features/attendance/presentation/screens/attendance_screen.dart';
import 'package:shiftly/features/employees/presentation/screens/add_employee_screen.dart';
import 'package:shiftly/features/employees/presentation/screens/employees_screen.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_screen.dart';
import 'package:shiftly/features/team_work/presentation/team_work_screen.dart';

class TeamHubScreen extends StatelessWidget {
  const TeamHubScreen({this.section = 'employees', super.key});
  final String section;
  @override
  Widget build(BuildContext context) {
    final timezone =
        context
            .read<SessionCoordinator?>()
            ?.state
            .activeMembership
            ?.workspace
            .timezone ??
        'Etc/UTC';
    if (section == 'employees') return const EmployeesScreen();
    if (section == 'attendance') {
      return HubSectionNavigation(
        fallback: '/employees',
        child: AttendanceScreen(timezone: timezone),
      );
    }
    final child = switch (section) {
      'invite' => AddEmployeeScreen(onDone: () => context.go('/employees')),
      'calendar' => AttendanceScreen(timezone: timezone, initialTab: 2),
      'leaveRequests' => AttendanceScreen(timezone: timezone, initialTab: 1),
      'corrections' => const TeamWorkScreen(initialTab: 'corrections'),
      'reports' => const AttendanceReportsScreen(),
      _ => const EmployeesScreen(),
    };
    return HubSectionFrame(
      title: 'Your team',
      fallback: '/employees',
      child: child,
    );
  }
}
