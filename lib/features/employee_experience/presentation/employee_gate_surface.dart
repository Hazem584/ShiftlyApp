import 'package:flutter/material.dart';
import 'package:shiftly/core/theme/employee_design.dart';

Widget gateSurface(BuildContext context, Widget child) {
  return Container(
    key: const Key('employee-attendance-gate'),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Theme.of(context).brightness == Brightness.dark
          ? EmployeeDesign.heroDark
          : EmployeeDesign.hero,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme
            .apply(bodyColor: Colors.white, displayColor: Colors.white),
      ),
      child: child,
    ),
  );
}
