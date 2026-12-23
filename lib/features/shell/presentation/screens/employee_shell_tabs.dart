import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/attendance/presentation/screens/employee_attendance_screen.dart';
import 'package:shiftly/features/chat/presentation/screens/chat_groups_screen.dart';
import 'package:shiftly/features/dashboard/presentation/screens/employee_dashboard_screen.dart';
import 'package:shiftly/features/profile/presentation/screens/profile_screen.dart';
import 'package:shiftly/features/tasks/presentation/employee_tasks_screen.dart';

List<Widget> buildEmployeeShellTabs(
  BuildContext context, {
  required int selectedIndex,
  required int initialAttendanceTab,
  Set<int>? mountedTabs,
}) {
  Widget tab(int index, Widget child) =>
      mountedTabs != null && !mountedTabs.contains(index)
      ? const SizedBox.shrink()
      : TickerMode(enabled: selectedIndex == index, child: child);

  return [
    tab(0, const EmployeeDashboardScreen()),
    tab(1, EmployeeAttendanceScreen(initialTab: initialAttendanceTab)),
    tab(2, const EmployeeTasksScreen()),
    tab(3, const ChatGroupsScreen(embedded: true)),
    tab(4, ProfileScreen(onLogout: context.read<SessionCoordinator>().signOut)),
  ];
}
