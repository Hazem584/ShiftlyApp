import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee_role.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/payroll/presentation/create_payroll_entry_dialog.dart';
import 'package:shiftly/features/payroll/presentation/payroll_entries_data_table.dart';
import 'package:shiftly/features/payroll/presentation/payroll_entry_tile.dart';
import 'package:shiftly/features/payroll/presentation/payroll_period_lock_card.dart';
import 'package:shiftly/features/payroll/presentation/payroll_policy_dialog.dart';
import 'package:shiftly/features/reports/presentation/attendance_reports_cubit.dart';

class ManagerPayrollEntriesScreen extends StatefulWidget {
  const ManagerPayrollEntriesScreen({
    required this.workspaceId,
    this.employeeId,
    this.employeeName,
    this.from,
    this.to,
    super.key,
  });

  final String workspaceId;
  final String? employeeId;
  final String? employeeName;
  final String? from;
  final String? to;

  @override
  State<ManagerPayrollEntriesScreen> createState() =>
      _ManagerPayrollEntriesScreenState();
}

class _ManagerPayrollEntriesScreenState
    extends State<ManagerPayrollEntriesScreen> {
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
    if (!getIt.isRegistered<PayrollRepository>()) {
      setState(() => _loading = false);
      return;
    }
    setState(() => (_loading = true, _error = null));
    try {
      final bundle = await getIt<PayrollRepository>().listEntries(
        widget.workspaceId,
        employeeMembershipId: widget.employeeId,
        from: widget.from,
        to: widget.to,
      );
      List<(String, String)> emps = _employees;
      if (widget.employeeId == null &&
          emps.isEmpty &&
          getIt.isRegistered<EmployeeRepository>()) {
        final page = await getIt<EmployeeRepository>().listEmployees(
          workspaceId: widget.workspaceId,
          page: 1,
          limit: 100,
        );
        emps = page.data
            .where((e) => e.role == EmployeeRole.employee)
            .map((e) => (e.id, e.displayName))
            .toList();
      }
      if (mounted) {
        setState(() => (_bundle = bundle, _employees = emps, _loading = false));
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => (_loading = false, _error = ApiErrorParser.parse(e).message),
        );
      }
    }
  }

  void _invalidateReports() {
    context.read<AttendanceReportsCubit?>()?.invalidate();
    context.read<DashboardCubit?>()?.invalidate();
  }

  Future<void> _review(String id, String decision) async {
    setState(() => _busy = true);
    try {
      await getIt<PayrollRepository>().reviewEntry(
        widget.workspaceId,
        id,
        decision: decision,
      );
      if (!mounted) return;
      _invalidateReports();
      await _load();
    } catch (e) {
      if (mounted) ToastService.error(context, message: ApiErrorParser.parse(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(String id) async {
    setState(() => _busy = true);
    try {
      await getIt<PayrollRepository>().cancelEntry(widget.workspaceId, id);
      if (!mounted) return;
      _invalidateReports();
      await _load();
    } catch (e) {
      if (mounted) ToastService.error(context, message: ApiErrorParser.parse(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openCreate() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => CreatePayrollEntryDialog(
        workspaceId: widget.workspaceId,
        currency: _bundle?.policy.currency ?? 'EGP',
        employees: _employees,
        fixedEmployeeId: widget.employeeId,
      ),
    );
    if (saved == true && mounted) {
      _invalidateReports();
      await _load();
    }
  }

  Future<void> _openPolicy() async {
    final policy = _bundle?.policy ?? const WorkspacePayrollPolicy();
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => PayrollPolicyDialog(
        workspaceId: widget.workspaceId,
        initial: policy,
      ),
    );
    if (saved == true && mounted) {
      _invalidateReports();
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = _bundle?.policy.currency ?? 'EGP';
    final all = _bundle?.entries ?? const [];
    final visible = all.where((e) {
      if (_filter == 'ALL') return true;
      if (_filter == 'PENDING') return e.status == 'PENDING';
      return e.kind == _filter;
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.employeeName ?? context.tr('Advances, bonuses & penalties'),
        ),
        actions: [
          IconButton(
            tooltip: context.tr('Lateness policy'),
            onPressed: _openPolicy,
            icon: const Icon(Icons.policy_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-payroll-entry'),
        onPressed: _loading ? null : _openCreate,
        icon: const Icon(Icons.add),
        label: Text(context.tr('Add payroll adjustment')),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
          children: [
            PayrollPeriodLockCard(workspaceId: widget.workspaceId, onChanged: _load),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in const [
                  ('ALL', 'All'),
                  ('PENDING', 'Pending'),
                  ('ADVANCE', 'Salary advances'),
                  ('BONUS', 'Bonuses'),
                  ('PENALTY', 'Penalties'),
                ])
                  ChoiceChip(
                    label: Text(context.tr(f.$2)),
                    selected: _filter == f.$1,
                    onSelected: (_) => setState(() => _filter = f.$1),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (_loading) const AppContentLoading(rows: 3),
            if (_error != null)
              Text(
                context.tr(_error!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (!_loading && _error == null && visible.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(context.tr('No payroll entries recorded yet.')),
                ),
              ),
            if (!_loading && visible.isNotEmpty && MediaQuery.sizeOf(context).width >= 900)
              PayrollEntriesDataTable(
                entries: visible,
                currency: currency,
                busy: _busy,
                onApprove: (id) => _review(id, 'APPROVED'),
                onReject: (id) => _review(id, 'REJECTED'),
                onCancel: _cancel,
              )
            else
              for (final entry in visible) ...[
                PayrollEntryTile(
                  entry: entry,
                  currency: currency,
                  busy: _busy,
                  onApprove: () => _review(entry.id, 'APPROVED'),
                  onReject: () => _review(entry.id, 'REJECTED'),
                  onCancel: () => _cancel(entry.id),
                ),
                const SizedBox(height: 10),
              ],
          ],
        ),
      ),
    );
  }
}
