import 'package:flutter/material.dart';
import 'package:shiftly/features/holidays/presentation/dialogs/create_holiday_dialog_state.dart';
import 'package:shiftly/features/holidays/presentation/dialogs/create_holiday_result.dart';

export 'package:shiftly/features/holidays/presentation/dialogs/create_holiday_result.dart';

Future<CreateHolidayResult?> showCreateHolidayDialog(
  BuildContext context, {
  required bool defaultPaid,
  required double defaultMultiplier,
}) {
  return showDialog<CreateHolidayResult>(
    context: context,
    builder: (_) => CreateHolidayDialog(
      defaultPaid: defaultPaid,
      defaultMultiplier: defaultMultiplier,
    ),
  );
}

class CreateHolidayDialog extends StatefulWidget {
  const CreateHolidayDialog({
    required this.defaultPaid,
    required this.defaultMultiplier,
    super.key,
  });

  final bool defaultPaid;
  final double defaultMultiplier;

  @override
  State<CreateHolidayDialog> createState() => CreateHolidayDialogState();
}
