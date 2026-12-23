import 'package:flutter/material.dart';

import 'employee_history_screen_state.dart';

class EmployeeHistoryScreen extends StatefulWidget {
  const EmployeeHistoryScreen({
    required this.timezone,
    this.calendar = false,
    super.key,
  });

  final String timezone;
  final bool calendar;

  @override
  State<EmployeeHistoryScreen> createState() => EmployeeHistoryScreenState();
}
