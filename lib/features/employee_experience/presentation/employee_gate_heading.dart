import 'package:flutter/material.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/widgets/busy_indicator.dart';

Widget gateHeading(
  String title, {
  required bool busy,
  required bool closed,
  required bool recovering,
}) => Semantics(
  header: true,
  liveRegion: busy,
  child: Row(
    children: [
      busy
          ? const SizedBox.square(dimension: 22, child: BusyIndicator())
          : Icon(
              recovering
                  ? Icons.sync
                  : closed
                  ? Icons.event_busy_outlined
                  : Icons.schedule_outlined,
              color: EmployeeDesign.mint,
              size: 26,
            ),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    ],
  ),
);
