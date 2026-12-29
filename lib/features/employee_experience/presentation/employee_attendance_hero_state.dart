import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/features/breaks/application/shift_break_controller.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_attendance_hero.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_attendance_hero_badge.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_attendance_hero_body.dart';

class EmployeeAttendanceHeroState extends State<EmployeeAttendanceHero> {
  Timer? _ticker;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTimer();
  }

  @override
  void didUpdateWidget(EmployeeAttendanceHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.attendance.isOpen != widget.attendance.isOpen) _syncTimer();
  }

  void _syncTimer() {
    if (!widget.attendance.isOpen || !TickerMode.valuesOf(context).enabled) {
      _ticker?.cancel();
      _ticker = null;
      return;
    }
    _ticker ??= Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.attendance;
    final breaks = context.read<ShiftBreakController?>();
    final now = widget.now?.call() ?? DateTime.now();
    final elapsed = (a.clockOutAt ?? now).difference(a.clockInAt).inSeconds;
    final net =
        (elapsed - (breaks?.takenSeconds ?? a.breakState?.consumedSeconds ?? 0))
            .clamp(0, 9999999);
    final h = (net ~/ 3600).toString().padLeft(2, '0');
    final m = (net % 3600 ~/ 60).toString().padLeft(2, '0');
    final isOvertime =
        a.isOpen && a.scheduledEndAt != null && now.isAfter(a.scheduledEndAt!);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final card = Container(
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
            onBreak: breaks?.running == true,
            isOpen: a.isOpen,
            overtime: isOvertime,
            dark: dark,
          ),
          const SizedBox(height: 18),
          EmployeeAttendanceHeroBody(
            attendance: a,
            timezone: widget.timezone,
            clockText: '$h:$m',
            now: now,
            overview: widget.overview,
            onOpen: widget.onOpen,
          ),
        ],
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return card;
    return Hero(
      tag: ('active-shift', a.workspaceId, a.id),
      flightShuttleBuilder: (_, _, _, _, destination) => Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          child: (destination.widget as Hero).child,
        ),
      ),
      child: card,
    );
  }
}
