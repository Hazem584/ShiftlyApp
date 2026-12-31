import 'package:flutter/material.dart';
import 'package:shiftly/core/theme/employee_design.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_formatters.dart';

import 'shift_duration_status.dart';
import 'shift_ring.dart';

class ShiftProgressBar extends StatelessWidget {
  const ShiftProgressBar({
    super.key,
    required this.scheduledStartAt,
    required this.scheduledEndAt,
    required this.now,
    required this.isOpen,
    required this.timezone,
    this.onHero = false,
  });

  final DateTime? scheduledStartAt, scheduledEndAt;
  final DateTime now;
  final bool isOpen, onHero;
  final String timezone;

  @override
  Widget build(BuildContext context) {
    final start = scheduledStartAt, end = scheduledEndAt;
    if (start == null || end == null || !end.isAfter(start)) {
      return const SizedBox.shrink();
    }
    final total = end.difference(start).inSeconds.clamp(1, 999999);
    final progress = (now.difference(start).inSeconds / total).clamp(0.0, 1.0);
    final isOvertime = isOpen && now.isAfter(end);
    final accent = isOvertime
        ? const Color(0xFFF59E0B)
        : (onHero
              ? EmployeeDesign.mint
              : Theme.of(context).colorScheme.primary);
    final track = onHero
        ? const Color(0xFF414966)
        : Theme.of(context).colorScheme.surfaceContainerHighest;
    final labelStyle = TextStyle(
      fontSize: 12,
      color: onHero
          ? EmployeeDesign.heroText
          : Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final statusText = shiftDurationStatus(context, now, end, isOvertime);
    if (onHero && isOpen) {
      return ShiftRing(
        progress: progress,
        accent: accent,
        track: track,
        status: statusText,
        hours:
            '${employeeTime(context, start, timezone)} – ${employeeTime(context, end, timezone)}',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: progress),
            duration: motionDuration(context, 380),
            curve: Curves.easeOutCubic,
            builder: (_, val, _) => LinearProgressIndicator(
              minHeight: 6,
              value: val,
              backgroundColor: track,
              valueColor: AlwaysStoppedAnimation(accent),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(employeeTime(context, start, timezone), style: labelStyle),
            Expanded(
              child: Text(
                statusText,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: labelStyle.copyWith(
                  color: isOvertime ? accent : labelStyle.color,
                  fontWeight: isOvertime ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            Text(employeeTime(context, end, timezone), style: labelStyle),
          ],
        ),
      ],
    );
  }
}
