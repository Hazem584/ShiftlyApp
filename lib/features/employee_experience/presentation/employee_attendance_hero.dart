import 'package:flutter/material.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_attendance_hero_state.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/flexible_attendance.dart';

class EmployeeAttendanceHero extends StatefulWidget {
  const EmployeeAttendanceHero({
    required this.attendance,
    required this.timezone,
    this.onOpen,
    this.overview = false,
    this.now,
    super.key,
  });

  final FlexibleAttendance attendance;
  final String timezone;
  final VoidCallback? onOpen;
  final bool overview;
  final DateTime Function()? now;

  @override
  State<EmployeeAttendanceHero> createState() => EmployeeAttendanceHeroState();
}
