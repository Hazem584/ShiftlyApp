import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';

Widget openAttendance(BuildContext context, VoidCallback onOpen) => TextButton(
  key: const Key('view-active-attendance'),
  onPressed: onOpen,
  style: TextButton.styleFrom(
    foregroundColor: EmployeeDesign.mint,
    padding: EdgeInsets.zero,
    alignment: AlignmentDirectional.centerStart,
  ),
  child: Row(
    children: [
      Expanded(child: Text(context.tr('View attendance'))),
      const Icon(Icons.arrow_forward, size: 18),
    ],
  ),
);
