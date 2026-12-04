import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/departments/domain/department_models.dart';
import 'package:shiftly/features/departments/domain/departments_repository.dart';
import 'package:shiftly/features/departments/presentation/widgets/role_permissions_body.dart';

class RolePermissionsScreen extends StatefulWidget {
  const RolePermissionsScreen({super.key});
  @override
  State<RolePermissionsScreen> createState() => _RolePermissionsScreenState();
}

class _RolePermissionsScreenState extends State<RolePermissionsScreen> {
  bool _loading = true, _saving = false;
  String? _error;
  String _selectedRole = 'HR';
  Map<String, RolePermissionConfig> _roles = {};

  DepartmentsRepository? get _repo =>
      getIt.isRegistered<DepartmentsRepository>() ? getIt<DepartmentsRepository>() : null;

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
      final data = await repo.getRolePermissions(member.workspace.id);
      if (!mounted) return;
      setState(() { _roles = Map.of(data.roles); _loading = false; });
    } catch (error) {
      if (!mounted) return;
      setState(() { _loading = false; _error = ApiErrorParser.parse(error).message; });
    }
  }

  Future<void> _save() async {
    final member = context.read<SessionCoordinator?>()?.state.activeMembership;
    final repo = _repo;
    if (member == null || repo == null) return;
    setState(() => _saving = true);
    try {
      final updated = await repo.updateRolePermissions(member.workspace.id, _roles);
      if (!mounted) return;
      setState(() { _roles = Map.of(updated.roles); _saving = false; });
      ToastService.success(context, message: 'Role permissions updated.');
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ToastService.error(context, message: ApiErrorParser.parse(error).message);
    }
  }

  void _setScope(String scope) {
    final current = _roles[_selectedRole];
    if (current != null) setState(() => _roles[_selectedRole] = current.copyWith(scope: scope));
  }

  void _togglePermission(String permKey, bool value) {
    final current = _roles[_selectedRole];
    if (current == null) return;
    setState(() => _roles[_selectedRole] = current.copyWith(permissions: Map<String, bool>.of(current.permissions)..[permKey] = value));
  }

  @override
  Widget build(BuildContext context) {
    final activeConfig = _roles[_selectedRole];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Roles & permissions'))),
      bottomNavigationBar: _loading || _error != null || activeConfig == null ? null : SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined),
            label: Text(context.tr('Save permissions')),
          ),
        ),
      ),
      body: _loading ? const Padding(padding: EdgeInsets.all(24), child: AppContentLoading(rows: 5))
          : _error != null ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(context.tr(_error!)), const SizedBox(height: 12), FilledButton(onPressed: _load, child: Text(context.tr('Retry')))]))
          : RolePermissionsBody(selectedRole: _selectedRole, activeConfig: activeConfig, onSelectRole: (r) => setState(() => _selectedRole = r), onChangeScope: _setScope, onTogglePermission: _togglePermission),
    );
  }
}
