import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/rbac/domain/entities/custom_role.dart';
import 'package:shiftly/features/rbac/domain/entities/rbac_catalog.dart';
import 'package:shiftly/features/rbac/domain/repositories/rbac_repository.dart';

import '../cubit/rbac_access_cubit.dart';
import '../widgets/role_list_card.dart';
import 'role_editor_screen.dart';
import 'roles_studio_screen.dart';

class RolesStudioScreenState extends State<RolesStudioScreen> {
  RbacCatalog? _catalog;
  List<CustomRole> _roles = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!getIt.isRegistered<RbacRepository>()) {
      setState(() => _loading = false);
      return;
    }
    setState(() => (_loading = true, _error = null));
    try {
      final repo = getIt<RbacRepository>();
      final results = await Future.wait([
        repo.getCatalog(widget.workspaceId),
        repo.listRoles(widget.workspaceId),
      ]);
      if (!mounted) return;
      setState(() {
        _catalog = results[0] as RbacCatalog;
        _roles = results[1] as List<CustomRole>;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => (_loading = false, _error = ApiErrorParser.parse(error).message));
    }
  }

  Future<void> _seedPresets() async {
    try {
      final seeded = await getIt<RbacRepository>().seedPresets(widget.workspaceId);
      if (!mounted) return;
      setState(() => _roles = seeded);
      context.read<RbacAccessCubit?>()?.refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ApiErrorParser.parse(error).message)));
    }
  }

  Future<void> _openEditor([CustomRole? role]) async {
    final catalog = _catalog;
    if (catalog == null) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => RoleEditorScreen(workspaceId: widget.workspaceId, catalog: catalog, existingRole: role)),
    );
    if (saved == true && mounted) {
      await _load();
      if (mounted) context.read<RbacAccessCubit?>()?.refresh();
    }
  }

  Future<void> _deleteRole(CustomRole role) async {
    try {
      await getIt<RbacRepository>().deleteRole(widget.workspaceId, role.id);
      if (!mounted) return;
      await _load();
      if (mounted) context.read<RbacAccessCubit?>()?.refresh();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ApiErrorParser.parse(error).message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Roles & permissions'))),
      floatingActionButton: _catalog == null
          ? null
          : FloatingActionButton.extended(onPressed: () => _openEditor(), icon: const Icon(Icons.add), label: Text(context.tr('Create role'))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_error!), const SizedBox(height: 12), FilledButton(onPressed: _load, child: Text(context.tr('Retry')))]))
          : _roles.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(context.tr('No custom roles yet')), const SizedBox(height: 12), FilledButton.icon(onPressed: _seedPresets, icon: const Icon(Icons.auto_awesome), label: Text(context.tr('Seed starter roles')))]))
          : RefreshIndicator(onRefresh: _load, child: ListView(padding: const EdgeInsets.all(16), children: _roles.map((r) => RoleListCard(role: r, onTap: () => _openEditor(r), onDelete: () => _deleteRole(r))).toList())),
    );
  }
}
