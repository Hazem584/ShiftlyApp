import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/confirm_action.dart';
import 'package:shiftly/core/widgets/status_snack.dart';
import 'package:shiftly/core/widgets/success_mark.dart';
import 'package:shiftly/features/fixed_shifts/domain/entities/eligible_shift_occurrence.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

import 'employee_active_attendance_screen.dart';
import 'employee_check_in_error.dart';
import 'employee_formatters.dart';
import 'employee_shift_status_eval.dart';

Future<void> employeeCheckIn(
  BuildContext context,
  EligibleShiftOccurrence value,
  String timezone, {
  bool fromDetails = false,
}) async {
  final cubit = context.read<FlexibleAttendanceCubit>();
  final scope = cubit.scope;
  bool ready() {
    if (cubit.isClosed || cubit.scope != scope || cubit.busy) return false;
    final check = EmployeeShiftStatusEval(cubit.state, value);
    return check.safe &&
        check.entry.canClockIn &&
        check.entry.scheduledStartAt == value.scheduledStartAt &&
        check.entry.scheduledEndAt == value.scheduledEndAt;
  }

  if (!ready()) return;
  final elig = cubit.state.eligibility;
  final notes = <String>[
    '${value.template.name} · ${value.operationalDate}',
    if (elig?.geofenceMode == 'ENFORCE')
      context.tr('You must be on-site at the workplace location to clock in.'),
    if ((elig?.selfieMode ?? 'OFF') != 'OFF')
      context.tr(
        'Front camera only · Look directly at the camera without sunglasses, mask, or face covering.',
      ),
  ];
  final confirmed = await confirmAction(
    context,
    title: 'Start your shift?',
    message: notes.join('\n\n'),
    action: 'Confirm check-in',
    actionKey: 'confirm-flexible-clock-in',
  );
  if (!confirmed || !context.mounted || !ready()) return;
  final result = await cubit.clockIn(value);
  if (!context.mounted ||
      scope != cubit.scope ||
      ModalRoute.of(context)?.isCurrent == false) {
    return;
  }
  if (result == FixedShiftMutationResult.queued) {
    showStatusSnack(
      context,
      context.tr('Attendance saved offline'),
      const Icon(Icons.cloud_upload_outlined),
    );
    if (fromDetails && Navigator.canPop(context)) Navigator.pop(context);
    return;
  }
  if (result == FixedShiftMutationResult.stale ||
      result == FixedShiftMutationResult.busy) {
    return;
  }
  if (result == FixedShiftMutationResult.success) {
    hapticLight();
    showStatusSnack(
      context,
      [
        context.tr('Check-in confirmed'),
        if (cubit.state.current case final a?)
          employeeTime(context, a.clockInAt, timezone),
      ].join(' · '),
      const SuccessMark(size: 26),
    );
    final route = MaterialPageRoute<void>(
      builder: (_) => EmployeeActiveAttendanceScreen(timezone: timezone),
    );
    if (fromDetails) {
      Navigator.pushReplacement(context, route);
    } else {
      Navigator.push(context, route);
    }
    return;
  }
  final errMsg =
      cubit.state.failure?.message ??
      'Could not complete check-in. Please verify your location and try again.';
  await showCheckInError(context, errMsg, cubit);
}
