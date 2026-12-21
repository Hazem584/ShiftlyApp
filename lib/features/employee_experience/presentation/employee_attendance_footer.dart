import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

import 'employee_attendance_actions.dart';

Widget attendanceFooter(
  BuildContext context,
  FlexibleAttendanceState state,
  bool safe,
) => state.current?.isOpen != true
    ? FilledButton(
        onPressed: () => context.push('/employee?tab=history'),
        child: Text(context.tr('View attendance history')),
      )
    : FilledButton(
        key: const Key('employee-check-out'),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        onPressed: safe ? () => employeeClockOut(context) : null,
        child: Text(
          context.tr(
            state.clockingOut ? 'Confirming your clock-out' : 'Check out',
          ),
        ),
      );
