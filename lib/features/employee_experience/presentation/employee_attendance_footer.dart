import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/widgets/slide_action_button.dart';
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
    : SlideActionButton(
        key: const Key('employee-check-out'),
        label: context.tr(
          state.clockingOut
              ? 'Confirming your clock-out'
              : 'Slide to check out',
        ),
        icon: Icons.logout_rounded,
        accentColor: EmployeeDesign.mint,
        allowTap: false,
        busy: state.clockingOut,
        onConfirmed: safe ? () => employeeClockOut(context) : null,
      );
