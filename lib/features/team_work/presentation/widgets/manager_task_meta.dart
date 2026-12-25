import 'package:flutter/material.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';

(String, IconData) managerTaskMeta(String kind) => switch (kind) {
  'CORRECTION' => ('Attendance correction', Icons.edit_calendar_outlined),
  'LEAVE' => ('Leave request', Icons.event_busy_outlined),
  'ATTENDANCE' => ('Attendance review', Icons.fact_check_outlined),
  'LATE' => ('Late arrival', Icons.schedule_outlined),
  'ABSENT' => ('Absent — no check-in', Icons.person_off_outlined),
  'OPEN' => ('Clock-out needs follow-up', Icons.timer_outlined),
  _ => ('Shift needs follow-up', Icons.calendar_month_outlined),
};

int managerTaskPriority(String kind) => switch (kind) {
  'OPEN' => 0,
  'LEAVE' || 'CORRECTION' || 'ATTENDANCE' => 1,
  'LATE' || 'ABSENT' => 2,
  _ => 3,
};

int compareManagerTasks(WorkTask a, WorkTask b) {
  final p = managerTaskPriority(a.kind).compareTo(managerTaskPriority(b.kind));
  return p != 0 ? p : b.createdAt.compareTo(a.createdAt);
}

(String, Color) managerTaskPriorityBadge(String kind, ColorScheme colors) =>
    switch (managerTaskPriority(kind)) {
      0 => ('Urgent', colors.error),
      1 => ('High', const Color(0xFFF97316)),
      _ => ('Medium', const Color(0xFFF59E0B)),
    };

Color managerTaskTone(String kind, ColorScheme colors) => switch (kind) {
  'OPEN' || 'ABSENT' => colors.error,
  'LATE' => const Color(0xFFF59E0B),
  'CORRECTION' || 'ATTENDANCE' => const Color(0xFF818CF8),
  'LEAVE' => const Color(0xFF34D399),
  _ => colors.primary,
};
