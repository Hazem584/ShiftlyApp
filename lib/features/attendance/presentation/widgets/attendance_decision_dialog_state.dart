import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/attendance/domain/entities/calendar_attendance_status.dart';
import 'package:shiftly/features/attendance/presentation/widgets/attendance_decision_dialog_helpers.dart';
import 'package:shiftly/features/manager_experience/presentation/manager_dialog.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/edit_attendance_day_submit.dart';
import 'package:shiftly/features/team_work/presentation/widgets/attendance_period_fields.dart';
import 'attendance_decision_dialog.dart';

class AttendanceDecisionDialogState extends State<AttendanceDecisionDialog> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  late final _fb = defaultAttendanceRange(widget.date ?? DateTime.now());
  late DateTime _start = _fb.start, _end = _fb.end;
  String _status = 'AUTO';
  String? _error;
  bool _saving = false;
  bool get _needsTimes =>
      widget.entry != null && widget.entry!.attendance == null && (_status == 'PRESENT' || _status == 'LATE');

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    if (entry?.decisionReason != null) {
      _status = entry!.status == CalendarAttendanceStatus.weekOff
          ? 'WEEK_OFF'
          : entry.status.name.toUpperCase();
    }
  }

  @override
  void dispose() { _reason.dispose(); super.dispose(); }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _saving) return;
    if (_needsTimes) {
      final pe = validateCompletedAttendancePeriod(_start, _end);
      if (pe != null) return setState(() => _error = pe);
    }
    setState(() => (_saving = true, _error = null));
    final reasonText = _reason.text.trim().isEmpty ? 'Updated by manager' : _reason.text.trim();
    try {
      if (_needsTimes && widget.date != null && getIt.isRegistered<TeamWorkRepository>()) {
        final d = widget.date!;
        await getIt<TeamWorkRepository>().recordAttendanceDay(
          widget.workspaceId, employeeMembershipId: widget.entry!.employeeMembershipId,
          assignmentId: widget.entry!.shift?.assignmentId,
          extraAuthorizationId: widget.entry!.shift?.extraAuthorizationId,
          operationalDate: WorkspaceTime.localDateKey(year: d.year, month: d.month, day: d.day),
          reasonKind: 'OTHER', clockIn: _start, clockOut: _end, reason: reasonText,
        );
      }
      await performAttendanceDecisionSave(
        repository: widget.repository, workspaceId: widget.workspaceId,
        year: widget.year, month: widget.month, revision: widget.revision,
        closeMonth: widget.closeMonth, entry: widget.entry, date: widget.date,
        status: _status, reason: reasonText,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => (_saving = false, _error = e is ApiException ? e.message : 'Could not save attendance decision. Refresh and try again.'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.entry != null ? 'Change attendance status' : widget.closeMonth ? 'Approve and close month' : 'Reopen attendance month';
    final tz = widget.entry?.attendance?.workspaceTimezone ?? 'Africa/Cairo';
    return ManagerDialog(
      title: Text(context.tr(title)),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...buildAttendanceDecisionContent(
                context: context, entry: widget.entry, date: widget.date, year: widget.year,
                month: widget.month, closeMonth: widget.closeMonth, status: _status, saving: _saving,
                onStatusChanged: (s) => setState(() => _status = s!), reasonController: _reason, error: _error,
              ),
              if (_needsTimes) ...[
                const SizedBox(height: 12),
                AttendancePeriodFields(start: _start, end: _end, timezone: tz, busy: _saving, onStart: (v) => setState(() => _start = v), onEnd: (v) => setState(() => _end = v)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: Text(context.tr('Cancel'))),
        FilledButton(onPressed: _saving ? null : _save, child: Text(context.tr(_saving ? 'Saving…' : 'Save decision'))),
      ],
    );
  }
}
