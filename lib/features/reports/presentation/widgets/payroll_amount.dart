import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';

Widget payrollAmount(BuildContext context, String label, String value) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(
              context.tr(label),
              style: const TextStyle(
                fontSize: 14,
                color: EmployeeDesign.heroText,
              ),
            ),
            MotionEntry(
              key: ValueKey(value),
              child: Text(
                value,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
