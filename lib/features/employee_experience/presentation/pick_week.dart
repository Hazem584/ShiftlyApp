import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/features/attendance/presentation/cubit/employee_attendance_calendar_cubit.dart';

Future<void> pickWeek(
  BuildContext context,
  DateTime month,
  int day,
  ValueChanged<int> move,
) async {
  final cubit = context.read<EmployeeAttendanceCalendarCubit?>();
  final scope = cubit?.scope;
  final date = await showDatePicker(
    context: context,
    initialDate: DateTime(month.year, month.month, day),
    firstDate: DateTime(month.year - 5),
    lastDate: DateTime(month.year + 5, 12, 31),
  );
  if (!context.mounted || date == null || scope != cubit?.scope) return;
  final week = (date.day - 1) ~/ 7;
  if (date.year == month.year && date.month == month.month) {
    move(week - (day - 1) ~/ 7);
  } else if (cubit != null) {
    await cubit.showWeek(date);
  }
}
