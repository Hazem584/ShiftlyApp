import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/features/breaks/application/shift_break_controller.dart';

import 'employee_attendance_hero.dart';
import 'employee_attendance_hero_badge.dart';
import 'employee_attendance_hero_body.dart';

class EmployeeAttendanceHeroState extends State<EmployeeAttendanceHero> {
  Timer? _ticker;
  (String, bool)? _display;
  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !TickerMode.valuesOf(context).enabled) return;
      if (_clock() != _display) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  (String, bool) _clock() {
    final a = widget.attendance;
    final controller = context.read<ShiftBreakController?>();
    final breaks = controller?.attendance == a.id ? controller : null;
    final elapsed = (a.clockOutAt ?? widget.now?.call() ?? DateTime.now())
        .difference(a.clockInAt)
        .inSeconds;
    final net =
        (elapsed - (breaks?.takenSeconds ?? a.breakState?.consumedSeconds ?? 0))
            .clamp(0, 9999999);
    final h = (net ~/ 3600).toString().padLeft(2, '0');
    final m = (net % 3600 ~/ 60).toString().padLeft(2, '0');
    return ('$h:$m', breaks?.running == true);
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.attendance;
    final display = _clock();
    _display = display;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      key: const Key('employee-attendance-hero'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: dark ? EmployeeDesign.heroDark : EmployeeDesign.hero,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EmployeeAttendanceHeroBadge(
            onBreak: display.$2,
            isOpen: a.isOpen,
            dark: dark,
          ),
          const SizedBox(height: 12),
          EmployeeAttendanceHeroBody(
            attendance: a,
            timezone: widget.timezone,
            clockText: display.$1,
            overview: widget.overview,
            onOpen: widget.onOpen,
          ),
        ],
      ),
    );
  }
}
