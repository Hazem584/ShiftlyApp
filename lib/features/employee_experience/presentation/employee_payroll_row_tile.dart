import 'package:flutter/material.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_row.dart';

class EmployeePayrollRowTile extends StatelessWidget {
  const EmployeePayrollRowTile({required this.row, this.onTap, super.key});

  final EmployeePayrollRow row;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final valueColor = row.isNegative
        ? colors.error
        : row.isPositive
        ? (colors.brightness == Brightness.dark
              ? Colors.tealAccent.shade100
              : Colors.teal.shade800)
        : colors.onSurface;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: onTap != null ? 44 : 28),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                row.label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: onTap != null ? FontWeight.w600 : null,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                row.value,
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: valueColor,
                  fontWeight:
                      (onTap != null || row.isPositive || row.isNegative)
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 2),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      key: row.tileKey,
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: content,
    );
  }
}
