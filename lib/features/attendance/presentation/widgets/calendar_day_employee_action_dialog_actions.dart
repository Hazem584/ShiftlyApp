import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/team_work/presentation/dialogs/edit_attendance_day_submit.dart';

import 'calendar_day_employee_action_dialog.dart';
import 'calendar_day_employee_loader.dart';

abstract class CalendarDayEmployeeActionDialogActions
    extends State<CalendarDayEmployeeActionDialog> {
  final reason = TextEditingController();
  late final _fb = defaultAttendanceRange(widget.date);
  late DateTime start = _fb.start, end = _fb.end;
  List<Employee> employees = const [];
  String? employeeId, error;
  String status = 'PRESENT';
  bool loading = true, saving = false;
  bool get needsTimes => status == 'PRESENT' || status == 'LATE';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await loadDayEmployees(widget);
      if (!mounted) return;
      setState(() {
        employees = list;
        employeeId = list.isNotEmpty ? list.first.id : null;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'Could not load active workspace members.';
      });
    }
  }

  Future<void> save() async {
    if (employeeId == null || saving) return;
    if (needsTimes) {
      final pe = validateCompletedAttendancePeriod(start, end);
      if (pe != null) return setState(() => error = pe);
    }
    setState(() => (saving = true, error = null));
    final d = widget.date;
    final dateStr = WorkspaceTime.localDateKey(
      year: d.year,
      month: d.month,
      day: d.day,
    );
    final reasonText = reason.text.trim().isEmpty
        ? 'Updated by manager'
        : reason.text.trim();
    try {
      if (needsTimes && widget.teamWorkRepository != null) {
        await widget.teamWorkRepository!.recordAttendanceDay(
          widget.workspaceId,
          employeeMembershipId: employeeId!,
          operationalDate: dateStr,
          reasonKind: 'OTHER',
          clockIn: start,
          clockOut: end,
          reason: reasonText,
        );
      }
      await widget.controlsRepository.decideDay(
        workspaceId: widget.workspaceId,
        employeeMembershipId: employeeId!,
        date: dateStr,
        status: status,
        reason: reasonText,
        revision: 0,
      );
      if (mounted) Navigator.pop(context, 'SAVED');
    } catch (e) {
      if (!mounted) return;
      setState(
        () => (
          saving = false,
          error = e is ApiException
              ? e.message
              : 'Could not save attendance decision. Refresh and try again.',
        ),
      );
    }
  }
}
