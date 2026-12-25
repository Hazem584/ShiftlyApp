import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/features/employees/presentation/dialogs/employee_compensation_preview.dart';

class EmployeeCompensationFields extends StatelessWidget {
  const EmployeeCompensationFields({
    super.key,
    required this.payType,
    required this.onPayTypeChanged,
    required this.monthly,
    required this.daily,
    required this.weekly,
    required this.weekDays,
    required this.shiftHours,
    required this.hourly,
    required this.days,
    required this.onChanged,
  });

  final PayType payType;
  final ValueChanged<PayType> onPayTypeChanged;
  final TextEditingController monthly, daily, weekly, weekDays;
  final TextEditingController shiftHours, hourly, days;
  final VoidCallback onChanged;

  Widget _field(
    BuildContext context,
    TextEditingController c,
    String label, {
    bool intOnly = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: TextField(
      controller: c,
      onChanged: (_) => onChanged(),
      keyboardType: intOnly
          ? TextInputType.number
          : const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: context.tr(label)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final workDays = int.tryParse(days.text.trim()) ?? 26;
    final wkDays = int.tryParse(weekDays.text.trim()) ?? 6;
    final shift = double.tryParse(shiftHours.text.trim()) ?? 8;
    final monthlyVal = double.tryParse(monthly.text.trim());
    final previewDay = computeEmployeeDailyRate(
      payType: payType,
      monthlySalary: monthlyVal,
      configuredDailyRate: double.tryParse(daily.text.trim()),
      weeklySalary: double.tryParse(weekly.text.trim()),
      weeklyWorkDays: wkDays,
      payrollWorkDays: workDays,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SegmentedButton<PayType>(
          segments: [
            for (final t in PayType.values)
              ButtonSegment(value: t, label: Text(context.tr(payTypeLabel(t)))),
          ],
          selected: {payType},
          onSelectionChanged: (s) {
            hapticSelection();
            onPayTypeChanged(s.first);
          },
        ),
        if (payType == PayType.monthly)
          _field(context, monthly, 'Monthly salary'),
        if (payType == PayType.daily) _field(context, daily, 'Daily rate'),
        if (payType == PayType.weekly) ...[
          _field(context, weekly, 'Weekly salary'),
          _field(context, weekDays, 'Workdays per week', intOnly: true),
        ],
        _field(context, days, 'Payroll workdays per month', intOnly: true),
        _field(context, shiftHours, 'Standard shift hours'),
        _field(context, hourly, 'Overtime hourly rate'),
        const SizedBox(height: 12),
        EmployeeCompensationPreview(
          payType: payType,
          dailyRate: previewDay,
          shiftHours: shift,
          overtimeRate: double.tryParse(hourly.text.trim()),
          payrollWorkDays: workDays,
          monthlySalary: monthlyVal,
        ),
      ],
    );
  }
}
