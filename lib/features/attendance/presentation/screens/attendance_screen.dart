import 'package:flutter/material.dart';

import 'attendance_screen_state.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({
    this.initialTab = 0,
    this.timezone = 'Etc/UTC',
    super.key,
  });

  final int initialTab;
  final String timezone;

  @override
  State<AttendanceScreen> createState() => AttendanceScreenState();
}
