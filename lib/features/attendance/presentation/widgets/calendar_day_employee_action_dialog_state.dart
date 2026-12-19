import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_decision_dialog_helpers.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_dialog.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/edit_attendance_day_submit.dart';
import 'package:shiftly/features/team_work/presentation/widgets/attendance_period_fields.dart';
import 'calendar_day_employee_action_dialog.dart';

class CalendarDayEmployeeActionDialogState
    extends State<CalendarDayEmployeeActionDialog> {
  final _reason = TextEditingController();
  late final _fb = defaultAttendanceRange(widget.date);
  late DateTime _start = _fb.start, _end = _fb.end;
  List<Employee> _employees = const [];
  String? _employeeId, _error;
  String _status = 'PRESENT';
  bool _loading = true, _saving = false;
  bool get _needsTimes => _status == 'PRESENT' || _status == 'LATE';

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() { _reason.dispose(); super.dispose(); }

  Future<void> _load() async {
    try {
      final page = await widget.employeeRepository.listEmployees(workspaceId: widget.workspaceId, limit: 100);
      final list = page.data.where((e) => e.role == EmployeeRole.employee).toList();
      if (!mounted) return;
      setState(() { _employees = list; _employeeId = list.isNotEmpty ? list.first.id : null; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => (_loading = false, _error = 'Could not load active workspace members.'));
    }
  }

  Future<void> _save() async {
    if (_employeeId == null || _saving) return;
    if (_needsTimes) {
      final pe = validateCompletedAttendancePeriod(_start, _end);
      if (pe != null) return setState(() => _error = pe);
    }
    setState(() => (_saving = true, _error = null));
    final d = widget.date;
    final dateStr = WorkspaceTime.localDateKey(year: d.year, month: d.month, day: d.day);
    final reasonText = _reason.text.trim().isEmpty ? 'Updated by manager' : _reason.text.trim();
    try {
      if (_needsTimes && widget.teamWorkRepository != null) {
        await widget.teamWorkRepository!.recordAttendanceDay(
          widget.workspaceId, employeeMembershipId: _employeeId!, operationalDate: dateStr,
          reasonKind: 'OTHER', clockIn: _start, clockOut: _end, reason: reasonText,
        );
      }
      await widget.controlsRepository.decideDay(
        workspaceId: widget.workspaceId, employeeMembershipId: _employeeId!,
        date: dateStr, status: _status, reason: reasonText, revision: 0,
      );
      if (mounted) Navigator.pop(context, 'SAVED');
    } catch (e) {
      if (!mounted) return;
      setState(() => (_saving = false, _error = e is ApiException ? e.message : 'Could not save attendance decision. Refresh and try again.'));
    }
  }

  @override
  Widget build(BuildContext context) => ManagerDialog(
    title: Text(context.tr('Set employee day status')),
    content: _loading
        ? const SizedBox(height: 80, child: Center(child: CircularProgressIndicator()))
        : SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(WorkspaceTime.localDateKey(year: widget.date.year, month: widget.date.month, day: widget.date.day)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(isExpanded: true, initialValue: _employeeId, decoration: InputDecoration(labelText: context.tr('Employee')), items: _employees.map((e) => DropdownMenuItem(value: e.id, child: Text(e.displayName, overflow: TextOverflow.ellipsis))).toList(), onChanged: _saving ? null : (v) => setState(() => _employeeId = v)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(isExpanded: true, initialValue: _status, decoration: InputDecoration(labelText: context.tr('Attendance status')), items: const ['PRESENT', 'LATE', 'ABSENT', 'WEEK_OFF', 'LEAVE', 'AUTO'].map((s) => DropdownMenuItem(value: s, child: Text(context.tr(attendanceDecisionLabel(s))))).toList(), onChanged: _saving ? null : (v) => setState(() => _status = v ?? 'PRESENT')),
                if (_needsTimes) ...[
                  const SizedBox(height: 12),
                  AttendancePeriodFields(start: _start, end: _end, timezone: widget.timezone, busy: _saving, onStart: (v) => setState(() => _start = v), onEnd: (v) => setState(() => _end = v)),
                ],
                const SizedBox(height: 12),
                TextFormField(controller: _reason, enabled: !_saving, minLines: 2, maxLines: 3, maxLength: 1000, decoration: InputDecoration(labelText: context.tr('Reason (optional)'))),
                if (_error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(context.tr(_error!), style: TextStyle(color: Theme.of(context).colorScheme.error))),
              ],
            ),
          ),
    actions: [
      TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: Text(context.tr('Cancel'))),
      FilledButton(onPressed: _saving || _loading || _employeeId == null ? null : _save, child: Text(context.tr(_saving ? 'Saving…' : 'Save decision'))),
    ],
  );
}
