import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/features/dashboard/domain/entities/employee_dashboard_summary.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_punctuality_streak_pill.dart';

class EmployeePunctualityCard extends StatelessWidget {
  const EmployeePunctualityCard({required this.summary, super.key});
  final EmployeeDashboardSummary summary;
  @override
  Widget build(BuildContext context) {
    if (summary.totalCheckInsMonth <= 0) return const SizedBox.shrink();
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final count = summary.onTimeCountMonth;
    final award = punctualityAward(count);
    final rate = summary.punctualityRateMonth;
    final hasStreak = count >= 3 && summary.lateCountMonth == 0;
    final badgeColor = rate >= 90
        ? palette.success
        : (rate >= 75 ? palette.warning : theme.colorScheme.error);
    return Card(
      key: const Key('employee-punctuality-card'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: palette.borderColor),
      ),
      child: MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: badgeColor.withValues(alpha: 0.12),
                    child: Icon(Icons.verified_outlined, color: badgeColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr('Monthly punctuality'),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${context.tr('On-time check-ins')}: ${summary.onTimeCountMonth} / ${summary.totalCheckInsMonth} · ${context.tr('Late')}: ${summary.lateCountMonth}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$rate%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: badgeColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  minHeight: 6,
                  value: (rate / 100).clamp(0.0, 1.0),
                  backgroundColor: badgeColor.withValues(alpha: 0.14),
                  valueColor: AlwaysStoppedAnimation(badgeColor),
                ),
              ),
              if (count >= 5)
                Chip(
                  avatar: const Icon(Icons.emoji_events_outlined),
                  label: Text(context.tr(award)),
                ),
              if (hasStreak) ...[
                const SizedBox(height: 10),
                EmployeePunctualityStreakPill(count: summary.onTimeCountMonth),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
