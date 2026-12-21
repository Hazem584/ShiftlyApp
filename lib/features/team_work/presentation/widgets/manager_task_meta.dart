import 'package:flutter/material.dart';

(String, IconData) managerTaskMeta(String kind) => switch (kind) {
  'CORRECTION' => ('Attendance correction', Icons.edit_calendar_outlined),
  'LEAVE' => ('Leave request', Icons.event_busy_outlined),
  'ATTENDANCE' => ('Attendance review', Icons.fact_check_outlined),
  'LATE' => ('Late arrival', Icons.schedule_outlined),
  'ABSENT' => ('Absent — no check-in', Icons.person_off_outlined),
  'OPEN' => ('Clock-out needs follow-up', Icons.timer_outlined),
  _ => ('Shift needs follow-up', Icons.calendar_month_outlined),
};
