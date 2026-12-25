import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/employees/presentation/dialogs/employee_compensation_dialog.dart';
import 'package:shiftly/features/employees/presentation/dialogs/employee_compensation_preview.dart';

class EmployeeCompensationDialogState extends State<EmployeeCompensationDialog> {
  late PayType _payType = widget.employee.payType;
  late final _monthly = TextEditingController(text: _fmt(widget.employee.monthlySalary));
  late final _daily = TextEditingController(text: _fmt(widget.employee.configuredDailyRate));
  late final _weekly = TextEditingController(text: _fmt(widget.employee.weeklySalary));
  late final _weekDays = TextEditingController(text: '${widget.employee.weeklyWorkDays}');
  late final _shiftHours = TextEditingController(text: widget.employee.standardShiftHours.toStringAsFixed(0));
  late final _hourly = TextEditingController(text: _fmt(widget.employee.hourlyRate));
  late final _days = TextEditingController(text: '${widget.employee.payrollWorkDays}');
  bool _saving = false;

  String _fmt(double? v) => v == null ? '' : v.toStringAsFixed(2);
  bool _ok(String t, double? v) => t.trim().isEmpty || (v != null && v.isFinite && v >= 0);

  @override
  void dispose() {
    for (final c in [_monthly, _daily, _weekly, _weekDays, _shiftHours, _hourly, _days]) { c.dispose(); }
    super.dispose();
  }

  Widget _field(TextEditingController c, String label, {bool integer = false}) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: TextField(
      controller: c, onChanged: (_) => setState(() {}),
      keyboardType: integer ? TextInputType.number : const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: context.tr(label)),
    ),
  );

  Future<void> _save() async {
    final monthly = double.tryParse(_monthly.text.trim()), daily = double.tryParse(_daily.text.trim());
    final weekly = double.tryParse(_weekly.text.trim()), hourly = double.tryParse(_hourly.text.trim());
    final days = int.tryParse(_days.text.trim()), wkDays = int.tryParse(_weekDays.text.trim());
    final shift = double.tryParse(_shiftHours.text.trim());
    if (days == null || days < 1 || days > 31 || wkDays == null || wkDays < 1 || wkDays > 7 ||
        shift == null || shift < 1 || shift > 24 || !_ok(_monthly.text, monthly) ||
        !_ok(_daily.text, daily) || !_ok(_weekly.text, weekly) || !_ok(_hourly.text, hourly)) {
      ToastService.error(context, message: 'Enter valid rates and 1–31 workdays.');
      return;
    }
    setState(() => _saving = true);
    try {
      await getIt<EmployeeRepository>().updateCompensation(
        workspaceId: widget.workspaceId, membershipId: widget.membershipId, payType: _payType,
        monthlySalary: _payType == PayType.monthly ? monthly : null,
        dailyRate: _payType == PayType.daily ? daily : null,
        weeklySalary: _payType == PayType.weekly ? weekly : null,
        weeklyWorkDays: wkDays, standardShiftHours: shift, hourlyRate: hourly, payrollWorkDays: days,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) { setState(() => _saving = false); ToastService.error(context, message: 'Could not update compensation.'); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = int.tryParse(_days.text.trim()) ?? 26, wkDays = int.tryParse(_weekDays.text.trim()) ?? 6;
    final shift = double.tryParse(_shiftHours.text.trim()) ?? 8, monthly = double.tryParse(_monthly.text.trim());
    final previewDay = computeEmployeeDailyRate(
      payType: _payType, monthlySalary: monthly, configuredDailyRate: double.tryParse(_daily.text.trim()),
      weeklySalary: double.tryParse(_weekly.text.trim()), weeklyWorkDays: wkDays, payrollWorkDays: days,
    );
    return AlertDialog(
      title: Text(context.tr('Salary & hourly rate')),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        SegmentedButton<PayType>(
          segments: [for (final t in PayType.values) ButtonSegment(value: t, label: Text(context.tr(payTypeLabel(t))))],
          selected: {_payType},
          onSelectionChanged: (s) { hapticSelection(); setState(() => _payType = s.first); },
        ),
        if (_payType == PayType.monthly) _field(_monthly, 'Monthly salary'),
        if (_payType == PayType.daily) _field(_daily, 'Daily rate'),
        if (_payType == PayType.weekly) ...[_field(_weekly, 'Weekly salary'), _field(_weekDays, 'Workdays per week', integer: true)],
        _field(_days, 'Payroll workdays per month', integer: true),
        _field(_shiftHours, 'Standard shift hours'),
        _field(_hourly, 'Overtime hourly rate'),
        const SizedBox(height: 12),
        EmployeeCompensationPreview(
          payType: _payType, dailyRate: previewDay, shiftHours: shift,
          overtimeRate: double.tryParse(_hourly.text.trim()), payrollWorkDays: days, monthlySalary: monthly,
        ),
      ])),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.of(context).pop(false), child: Text(context.tr('Cancel'))),
        FilledButton(onPressed: _saving ? null : _save, child: Text(context.tr('Save'))),
      ],
    );
  }
}
