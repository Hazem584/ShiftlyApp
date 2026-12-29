import 'package:flutter/material.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_search_bar_state.dart';

class EmployeeSearchBar extends StatefulWidget {
  const EmployeeSearchBar({
    required this.onChanged,
    this.initialQuery = '',
    this.status,
    this.attendanceFilter,
    this.onAttendanceChanged,
    this.onStatusChanged,
    this.focus,
    super.key,
  });

  final FocusNode? focus;
  final String initialQuery;
  final ValueChanged<String> onChanged;
  final EmployeeStatusFilter? status;
  final EmployeeAttendanceFilter? attendanceFilter;
  final ValueChanged<EmployeeAttendanceFilter?>? onAttendanceChanged;
  final ValueChanged<EmployeeStatusFilter?>? onStatusChanged;

  @override
  State<EmployeeSearchBar> createState() => EmployeeSearchBarState();
}
