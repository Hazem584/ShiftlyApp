import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/confirm_action.dart';
import 'package:shiftly/core/widgets/status_snack.dart';
import 'package:shiftly/features/breaks/application/shift_break_controller.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

Future<void> employeeClockOut(BuildContext context) async {
  final cubit = context.read<FlexibleAttendanceCubit>();
  final id = cubit.state.current?.id;
  final breaks = context.read<ShiftBreakController?>();
  bool blocked() =>
      cubit.isClosed ||
      cubit.state.current?.id != id ||
      cubit.state.current?.isOpen != true ||
      cubit.state.clockOutQueued ||
      breaks?.busy == true ||
      cubit.busy ||
      cubit.state.recoveryBlocked ||
      cubit.state.failure != null;
  if (id == null || blocked()) {
    return;
  }
  final confirmed = await confirmAction(
    context,
    title: 'Finish your shift?',
    message: context.tr(
      'Your final worked duration will be calculated by the server.',
    ),
    action: 'Confirm check-out',
    actionKey: 'confirm-employee-clock-out',
  );
  if (!confirmed || !context.mounted || blocked()) return;
  final result = await cubit.clockOut();
  if (result == FixedShiftMutationResult.success) {
    hapticLight();
    await breaks?.finishFor(id);
  }
  if (!context.mounted) return;
  if (result == FixedShiftMutationResult.failure) {
    showStatusSnack(
      context,
      context.tr('Could not clock out. Check your attendance and retry.'),
      const Icon(Icons.error_outline_rounded),
    );
  }
}
