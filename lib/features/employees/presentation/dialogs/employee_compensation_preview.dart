import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/pay_type.dart';

class EmployeeCompensationPreview extends StatelessWidget {
  const EmployeeCompensationPreview({
    super.key,
    required this.payType,
    required this.dailyRate,
    required this.shiftHours,
    required this.overtimeRate,
    required this.payrollWorkDays,
    this.monthlySalary,
  });

  final PayType payType;
  final double? dailyRate, monthlySalary, overtimeRate;
  final double shiftHours;
  final int payrollWorkDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final day = dailyRate ?? 0;
    final estimated = payType == PayType.monthly
        ? (monthlySalary ?? 0)
        : day * payrollWorkDays;
    final shiftHourly = shiftHours > 0 ? day / shiftHours : 0;
    final ot = overtimeRate ?? 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            '${context.tr('Daily rate')}: ${day.toStringAsFixed(2)}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${context.tr('Overtime hourly rate')}: ${ot > 0 ? ot.toStringAsFixed(2) : shiftHourly.toStringAsFixed(2)}',
            style: theme.textTheme.bodySmall,
          ),
          Text(
            '${context.tr('Estimated monthly')}: ${estimated.toStringAsFixed(2)}',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
