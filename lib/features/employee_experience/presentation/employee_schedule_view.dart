import 'package:flutter/material.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_schedule_view_state.dart';

class EmployeeScheduleView extends StatefulWidget {
  const EmployeeScheduleView({required this.timezone, this.now, super.key});
  final String timezone;
  final DateTime Function()? now;

  @override
  State<EmployeeScheduleView> createState() => EmployeeScheduleViewState();
}
