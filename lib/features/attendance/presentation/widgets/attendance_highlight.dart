import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';

class AttendanceHighlight extends StatelessWidget {
  const AttendanceHighlight({
    super.key,
    required this.record,
    required this.changed,
    required this.child,
  });
  final AttendanceRecordApi record;
  final bool changed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      key: ValueKey((record.id, record.clockInAt, record.clockOutAt)),
      tween: Tween(begin: changed ? .2 : 0, end: 0),
      duration: motionDuration(context, 900),
      curve: Curves.easeInOut,
      builder: (_, value, child) => DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          color: colors.primary.withValues(alpha: value),
          borderRadius: BorderRadius.circular(14),
        ),
        child: child,
      ),
      child: child,
    );
  }
}
