import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_breakdown_body.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_breakdown_helpers.dart';
import 'package:shiftly/features/employee_experience/presentation/employee_payroll_breakdown_sheet.dart';

class EmployeePayrollBreakdownSheetState
    extends State<EmployeePayrollBreakdownSheet> {
  List<AttendanceRecordApi> _records = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ws = widget.workspaceId;
    if (ws == null || !getIt.isRegistered<AttendanceRepository>()) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    setState(() => (_loading = true, _error = null));
    final d = widget.monthDate;
    final from = DateTime(d.year, d.month, 1);
    final to = DateTime(d.year, d.month + 1, 0, 23, 59, 59);
    try {
      final page = await getIt<AttendanceRepository>().listMyAttendance(
        ws,
        AttendanceQuery(page: 1, limit: 100, from: from, to: to),
      );
      if (mounted) {
        setState(() {
          _records = filterBreakdownRecords(widget.kind, page.data);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => (_loading = false, _error = ApiErrorParser.parse(e).message),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => EmployeePayrollBreakdownBody(
    kind: widget.kind,
    summary: widget.summary,
    dailyRate: widget.dailyRate,
    hidden: widget.hidden,
    loading: _loading,
    error: _error,
    records: _records,
    onRetry: _load,
  );
}
