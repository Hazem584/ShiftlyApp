import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/theme/app_theme.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/auth/domain/entities/workspace_role.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';
import 'package:shiftly/features/departments/domain/departments_repository.dart';
import 'package:shiftly/features/departments/presentation/controllers/departments_actions.dart';
import 'package:shiftly/features/departments/presentation/widgets/department_card.dart';
import 'package:shiftly/features/departments/presentation/widgets/departments_empty_state.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_repository.dart';

class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key});
  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen> {
  bool _loading = true, _busy = false;
  String? _error;
  List<DepartmentModel> _departments = const [];
  List<Employee> _employees = const [];

  DepartmentsRepository? get _repo => getIt.isRegistered<DepartmentsRepository>() ? getIt<DepartmentsRepository>() : null;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final member = context.read<SessionCoordinator?>()?.state.activeMembership;
    final repo = _repo;
    if (member == null || repo == null) {
      setState(() { _loading = false; _error = member == null ? 'No active workspace' : null; });
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final empFuture = context.read<EmployeeRepository>().listEmployees(workspaceId: member.workspace.id, status: EmployeeStatusFilter.active, limit: 100).then<List<Employee>>((p) => p.data).catchError((_) => _employees);
      final depts = await repo.listDepartments(member.workspace.id);
      final emps = await empFuture;
      if (!mounted) return;
      setState(() { _departments = depts; _employees = emps; _loading = false; });
    } catch (error) {
      if (!mounted) return;
      setState(() { _loading = false; _error = ApiErrorParser.parse(error).message; });
    }
  }

  Future<void> _run(Future<bool> Function(String wsId, DepartmentsRepository repo) action) async {
    final member = context.read<SessionCoordinator?>()?.state.activeMembership;
    final repo = _repo;
    if (member == null || repo == null) return;
    setState(() => _busy = true);
    final changed = await action(member.workspace.id, repo);
    if (!mounted) return;
    setState(() => _busy = false);
    if (changed) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final member = context.watch<SessionCoordinator?>()?.state.activeMembership;
    final isOwnerManager = member?.role == WorkspaceRole.manager;
    final canManage = isOwnerManager || (member?.myPermissions['manage_departments'] ?? false);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Departments')), actions: [
        IconButton(tooltip: context.tr('Refresh'), onPressed: _loading || _busy ? null : _load, icon: const Icon(Icons.refresh_rounded)),
      ]),
      floatingActionButton: canManage ? FloatingActionButton.extended(
        backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Theme.of(context).colorScheme.onPrimary,
        onPressed: _busy ? null : () => _run((wsId, repo) => runSaveDepartmentAction(context, repo: repo, workspaceId: wsId, employees: _employees)),
        icon: const Icon(Icons.add_business_outlined), label: Text(context.tr('New department')),
      ) : null,
      body: _loading ? const Padding(padding: EdgeInsets.all(24), child: AppContentLoading(rows: 4))
          : _error != null ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(context.tr(_error!)), const SizedBox(height: 12), FilledButton(onPressed: _load, child: Text(context.tr('Retry')))]))
          : _departments.isEmpty ? const DepartmentsEmptyState()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: _departments.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.m),
                itemBuilder: (context, i) => DepartmentCard(
                  department: _departments[i], canManage: canManage, isOwnerManager: isOwnerManager,
                  onEdit: () => _run((wsId, repo) => runSaveDepartmentAction(context, repo: repo, workspaceId: wsId, employees: _employees, existing: _departments[i])),
                  onAssignMembers: () => _run((wsId, repo) => runAssignMembersAction(context, repo: repo, workspaceId: wsId, department: _departments[i], employees: _employees)),
                  onDelete: () => _run((wsId, repo) => runDeleteDepartmentAction(context, repo: repo, workspaceId: wsId, department: _departments[i])),
                ),
              ),
            ),
    );
  }
}
