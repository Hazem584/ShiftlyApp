import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/live_pulse_dot.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

class EmployeeAttendanceHeroBadge extends StatelessWidget {
  const EmployeeAttendanceHeroBadge({
    required this.onBreak,
    required this.isOpen,
    required this.dark,
    this.overtime = false,
    super.key,
  });

  final bool onBreak, isOpen, dark, overtime;

  @override
  Widget build(BuildContext context) {
    final isOt = overtime && isOpen && !onBreak;
    final fg = isOt
        ? const Color(0xFFF59E0B)
        : (dark ? const Color(0xFF88E3BF) : const Color(0xFF116B57));
    final bg = isOt
        ? const Color(0xFFF59E0B).withValues(alpha: dark ? 0.18 : 0.14)
        : (dark ? const Color(0xFF163D35) : const Color(0xFFDCF5EA));
    final raw = isOt
        ? 'Overtime'
        : onBreak
        ? '● On break'
        : isOpen
        ? '● On shift'
        : 'Shift complete';
    final label = context.tr(raw).replaceAll('●', '').trim();
    return AnimatedContainer(
      duration: motionDuration(context, 240),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isOt)
            Icon(Icons.local_fire_department_rounded, size: 13, color: fg)
          else if (isOpen)
            LivePulseDot(color: fg, size: 7, active: isOpen)
          else
            Icon(Icons.circle, size: 7, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
