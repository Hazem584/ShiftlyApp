import 'package:flutter/material.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/flexible_attendance.dart';

import 'employee_break_panel_state.dart';

class EmployeeBreakPanel extends StatefulWidget {
  const EmployeeBreakPanel({
    required this.attendance,
    required this.timezone,
    this.enabled = true,
    super.key,
  });
  final FlexibleAttendance attendance;
  final String timezone;
  final bool enabled;
  @override
  State<EmployeeBreakPanel> createState() => EmployeeBreakPanelState();
}
