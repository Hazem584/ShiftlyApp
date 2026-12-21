import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/eligible_shift_occurrence.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

import 'employee_check_in.dart';
import 'employee_page.dart';
import 'employee_shift_details_body.dart';
import 'employee_shift_details_footer.dart';
import 'employee_shift_status_eval.dart';

class EmployeeShiftDetailsScreen extends StatelessWidget {
  const EmployeeShiftDetailsScreen({
    required this.entry,
    required this.timezone,
    super.key,
  });

  final EligibleShiftOccurrence entry;
  final String timezone;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FlexibleAttendanceCubit, FlexibleAttendanceState>(
        builder: (context, state) {
          final eval = EmployeeShiftStatusEval(state, entry);
          return EmployeePage(
            title: 'Shift details',
            footer: EmployeeShiftDetailsFooter(
              eval: eval,
              timezone: timezone,
              onCheckIn: (value) =>
                  employeeCheckIn(context, value, timezone, fromDetails: true),
            ),
            child: EmployeeShiftDetailsBody(eval: eval, timezone: timezone),
          );
        },
      );
}
