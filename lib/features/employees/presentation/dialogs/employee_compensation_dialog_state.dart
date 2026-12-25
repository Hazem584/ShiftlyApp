import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/employees/presentation/dialogs/employee_compensation_dialog.dart';
import 'package:shiftly/features/employees/presentation/dialogs/employee_compensation_fields.dart';
import 'package:shiftly/features/employees/presentation/dialogs/employee_compensation_save.dart';

class EmployeeCompensationDialogState
    extends State<EmployeeCompensationDialog> {
  late PayType _payType = widget.employee.payType;
  late final _monthly = TextEditingController(
    text: _fmt(widget.employee.monthlySalary),
  );
  late final _daily = TextEditingController(
    text: _fmt(widget.employee.configuredDailyRate),
  );
  late final _weekly = TextEditingController(
    text: _fmt(widget.employee.weeklySalary),
  );
  late final _weekDays = TextEditingController(
    text: '${widget.employee.weeklyWorkDays}',
  );
  late final _shiftHours = TextEditingController(
    text: widget.employee.standardShiftHours.toStringAsFixed(0),
  );
  late final _hourly = TextEditingController(
    text: _fmt(widget.employee.hourlyRate),
  );
  late final _days = TextEditingController(
    text: '${widget.employee.payrollWorkDays}',
  );
  bool _saving = false;

  String _fmt(double? v) => v == null ? '' : v.toStringAsFixed(2);

  @override
  void dispose() {
    for (final c in [
      _monthly,
      _daily,
      _weekly,
      _weekDays,
      _shiftHours,
      _hourly,
      _days,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await saveEmployeeCompensation(
      context,
      workspaceId: widget.workspaceId,
      membershipId: widget.membershipId,
      payType: _payType,
      monthlyText: _monthly.text,
      dailyText: _daily.text,
      weeklyText: _weekly.text,
      weekDaysText: _weekDays.text,
      shiftHoursText: _shiftHours.text,
      hourlyText: _hourly.text,
      daysText: _days.text,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr('Salary & hourly rate')),
    content: SingleChildScrollView(
      child: EmployeeCompensationFields(
        payType: _payType,
        onPayTypeChanged: (t) => setState(() => _payType = t),
        monthly: _monthly,
        daily: _daily,
        weekly: _weekly,
        weekDays: _weekDays,
        shiftHours: _shiftHours,
        hourly: _hourly,
        days: _days,
        onChanged: () => setState(() {}),
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.of(context).pop(false),
        child: Text(context.tr('Cancel')),
      ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(context.tr('Save')),
      ),
    ],
  );
}
