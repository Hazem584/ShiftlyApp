import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';

Future<void> showCheckInError(
  BuildContext context,
  String errMsg,
  FlexibleAttendanceCubit cubit,
) async {
  await showDialog<void>(
    context: context,
    builder: (dialogCtx) => AlertDialog(
      title: Text(context.tr('Check-in blocked')),
      content: Text(context.tr(errMsg)),
      actions: [
        FilledButton(
          onPressed: () {
            Navigator.of(dialogCtx).pop();
            cubit.load(refresh: true);
          },
          child: Text(context.tr('OK')),
        ),
      ],
    ),
  );
}
