import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_attendance_hero_badge.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/attendance_presentation.dart';

class ActiveAttendanceHeader extends StatelessWidget {
  const ActiveAttendanceHeader({
    required this.attendance,
    required this.isOvertime,
    super.key,
  });

  final FlexibleAttendance attendance;
  final bool isOvertime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final kindLabel = attendance.occurrenceKind == 'EXTRA'
        ? 'Authorized extra shift'
        : 'Scheduled shift';
    return Row(
      children: [
        Container(
          width: 6,
          height: 42,
          decoration: BoxDecoration(
            color: attendanceTemplateColor(
              attendance.templateColor ?? '#334155',
            ),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                attendance.templateName ?? context.tr('Fixed shift'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                context.tr(kindLabel),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        EmployeeAttendanceHeroBadge(
          onBreak: false,
          isOpen: true,
          overtime: isOvertime,
          dark: dark,
        ),
      ],
    );
  }
}
