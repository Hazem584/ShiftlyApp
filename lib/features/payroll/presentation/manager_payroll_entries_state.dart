import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/payroll/presentation/manager_payroll_entries_helpers.dart';
import 'package:shiftly/features/payroll/presentation/manager_payroll_entries_loader.dart';
import 'package:shiftly/features/payroll/presentation/manager_payroll_entries_scaffold.dart';
import 'package:shiftly/features/payroll/presentation/manager_payroll_entries_screen.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

class ManagerPayrollEntriesState extends State<ManagerPayrollEntriesScreen> {
  PayrollEntriesBundle? _bundle;
  List<(String, String)> _employees = const [];
  String _filter = 'ALL';
  bool _loading = true, _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => (_loading = true, _error = null));
    try {
      final res = await loadManagerPayrollEntries(
        workspaceId: widget.workspaceId,
        existingEmployees: _employees,
        employeeId: widget.employeeId,
        from: widget.from,
        to: widget.to,
      );
      if (mounted) {
        setState(
          () => (_bundle = res.$1, _employees = res.$2, _loading = false),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => (_loading = false, _error = ApiErrorParser.parse(e).message),
        );
      }
    }
  }

  void _invalidate() {
    context.read<AttendanceReportsCubit?>()?.invalidate();
    context.read<DashboardCubit?>()?.invalidate();
  }

  Future<void> _mutate(Future<void> Function(PayrollRepository) action) =>
      runPayrollMutation(
        context: context,
        action: () => action(getIt<PayrollRepository>()),
        setBusy: (v) => setState(() => _busy = v),
        onInvalidate: _invalidate,
        onReload: _load,
      );

  @override
  Widget build(BuildContext context) {
    final policy = _bundle?.policy ?? const WorkspacePayrollPolicy();
    final visible = filterManagerPayrollEntries(
      _bundle?.entries ?? const [],
      _filter,
    );
    return buildManagerPayrollScaffold(
      context: context,
      workspaceId: widget.workspaceId,
      employeeId: widget.employeeId,
      employeeName: widget.employeeName,
      policy: policy,
      employees: _employees,
      filter: _filter,
      loading: _loading,
      busy: _busy,
      error: _error,
      visible: visible,
      onOpenDialog: (dialog) => openManagerPayrollDialog(
        context: context,
        dialog: dialog,
        onInvalidate: _invalidate,
        onReload: _load,
      ),
      onRefresh: _load,
      onFilterChanged: (v) => setState(() => _filter = v),
      onReview: (id, d) =>
          _mutate((r) => r.reviewEntry(widget.workspaceId, id, decision: d)),
      onCancel: (id) => _mutate((r) => r.cancelEntry(widget.workspaceId, id)),
    );
  }
}
