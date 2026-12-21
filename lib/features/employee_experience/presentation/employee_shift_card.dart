import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/surface_card.dart';

class EmployeeShiftCard extends StatelessWidget {
  const EmployeeShiftCard({
    required this.date,
    required this.title,
    required this.hours,
    required this.label,
    required this.onTap,
    this.detail,
    this.trailing,
    this.statusColor,
    this.statusSurface,
    this.icon = Icons.schedule_rounded,
    super.key,
  });

  final String date, title, hours, label;
  final String? detail;
  final Color? statusColor, statusSurface;
  final IconData icon;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SurfaceCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                date,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: statusSurface ?? colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: statusColor ?? colors.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              ?trailing,
              Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(icon, size: 18, color: colors.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(child: Text(hours, style: theme.textTheme.bodyMedium)),
            ],
          ),
          if (detail != null) ...[
            const Divider(height: 22),
            Text(detail!, style: theme.textTheme.labelLarge),
          ],
        ],
      ),
    );
  }
}
