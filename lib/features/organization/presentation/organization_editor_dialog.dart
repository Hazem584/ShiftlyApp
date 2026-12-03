import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_result.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/organization/domain/organization_models.dart';

import 'organization_cubit.dart';
import 'organization_state.dart';

class OrganizationEditorDialog extends StatefulWidget {
  const OrganizationEditorDialog({
    required this.cubit,
    required this.mode,
    this.department,
    this.role,
    super.key,
  });
  final OrganizationCubit cubit;
  final String mode;
  final OrganizationDepartment? department;
  final OrganizationRole? role;
  @override
  State<OrganizationEditorDialog> createState() =>
      _OrganizationEditorDialogState();
}

class _OrganizationEditorDialogState extends State<OrganizationEditorDialog> {
  late final int _ownerGeneration;
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  final _search = TextEditingController();
  late final OrganizationLoaded _source;
  late Set<String> _members, _permissions;
  String? _department, _member, _role;
  String _kind = 'CUSTOM';
  bool _descendants = false, _allHistory = false, _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _ownerGeneration = widget.cubit.generation;
    _source = widget.cubit.state as OrganizationLoaded;
    _name = TextEditingController(
      text: widget.department?.name ?? widget.role?.name,
    );
    _department = widget.department?.parentId;
    _members = {...?widget.department?.memberIds};
    _permissions = {...?widget.role?.permissions};
  }

  @override
  void dispose() {
    _name.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.cubit.isClosed || widget.cubit.generation != _ownerGeneration) {
      setState(() => _error = 'Workspace changed');
      return;
    }
    if (_busy || !_form.currentState!.validate()) return;
    if (widget.mode == 'department') {
      widget.cubit.department(
        widget.department?.id,
        _name.text,
        _department,
        _members.toList(),
      );
    }
    if (widget.mode == 'role') {
      widget.cubit.role(widget.role?.id, _name.text, _permissions.toList());
    }
    if (widget.mode == 'grant') {
      if (_member == null || _role == null) {
        setState(() => _error = 'Choose a person and role');
        return;
      }
      widget.cubit.grant(null, _member!, _role!, _department, _descendants);
    }
    if (widget.mode == 'chat') {
      setState(() => _busy = true);
      final result = await widget.cubit.createChat(
        _name.text,
        _kind,
        _department,
        _members.toList(),
        _allHistory,
      );
      if (!mounted) return;
      if (result case ApiFailure(:final failure)) {
        setState(() {
          _busy = false;
          _error =
              '${failure.message}${failure.requestId == null ? '' : ' · ${failure.requestId}'}';
        });
        return;
      }
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final config = _source.draft;
    final mode = widget.mode;
    final people = _source.snapshot.people.where(
      (p) => p.name.toLowerCase().contains(_search.text.trim().toLowerCase()),
    );
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        title: Text(
          context.tr(switch (mode) {
            'department' => 'Department',
            'role' => 'Role and permissions',
            'grant' => 'Assign authority',
            _ => 'Create team chat',
          }),
        ),
        scrollable: true,
        content: SizedBox(
          width: 540,
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mode != 'grant')
                  TextFormField(
                    controller: _name,
                    enabled: !_busy,
                    maxLength: 80,
                    decoration: InputDecoration(labelText: context.tr('Name')),
                    validator: (v) => (v?.trim().isEmpty ?? true)
                        ? context.tr('Name is required')
                        : null,
                  ),
                if (mode == 'department' ||
                    mode == 'grant' ||
                    mode == 'chat') ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _department ?? '',
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.tr(
                        mode == 'department' ? 'Parent department' : 'Scope',
                      ),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(
                          context.tr(
                            mode == 'department'
                                ? 'Company level'
                                : 'Whole company',
                          ),
                        ),
                      ),
                      for (final d in config.departments.where(
                        (d) => d.id != widget.department?.id,
                      ))
                        DropdownMenuItem(
                          value: d.id,
                          child: Text(d.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: _busy
                        ? null
                        : (v) =>
                              setState(() => _department = v == '' ? null : v),
                  ),
                ],
                if (mode == 'role') ...[
                  const SizedBox(height: 12),
                  Text(context.tr('Choose the actions this role may perform')),
                  for (final permission in _source.snapshot.permissionCatalog)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(context.tr(permission)),
                      value: _permissions.contains(permission),
                      onChanged: (v) => setState(
                        () => v == true
                            ? _permissions.add(permission)
                            : _permissions.remove(permission),
                      ),
                    ),
                ],
                if (mode == 'grant') ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    decoration: InputDecoration(labelText: context.tr('Role')),
                    items: [
                      for (final role in config.roles)
                        DropdownMenuItem(
                          value: role.id,
                          child: Text(role.name),
                        ),
                    ],
                    onChanged: (v) => setState(() => _role = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.tr('Include child departments')),
                    value: _descendants,
                    onChanged: _department == null
                        ? null
                        : (v) => setState(() => _descendants = v),
                  ),
                ],
                if (mode == 'chat') ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _kind,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: context.tr('Group type'),
                    ),
                    items: [
                      for (final kind in ['CUSTOM', 'OFFICIAL', 'INTERNAL'])
                        DropdownMenuItem(
                          value: kind,
                          child: Text(context.tr(kind)),
                        ),
                    ],
                    onChanged: _busy ? null : (v) => setState(() => _kind = v!),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      context.tr(
                        'Only group members can read messages. Company authority does not grant chat access.',
                      ),
                    ),
                  ),
                  if (_kind == 'OFFICIAL') ...[
                    Text(
                      context.tr(
                        'Workspace managers and the creator are required members of official groups.',
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        context.tr('Share earlier messages with new members'),
                      ),
                      value: _allHistory,
                      onChanged: _busy
                          ? null
                          : (v) => setState(() => _allHistory = v),
                    ),
                  ] else
                    Text(
                      context.tr('New members only see messages from joining.'),
                    ),
                ],
                if (mode != 'role') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    enabled: !_busy,
                    decoration: InputDecoration(
                      labelText: context.tr('Search people'),
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  SizedBox(
                    height: 220,
                    child: ListView(
                      children: [
                        for (final person in people)
                          if (mode == 'grant')
                            ListTile(
                              title: Text(person.name),
                              leading: Icon(
                                _member == person.id
                                    ? Icons.radio_button_checked
                                    : Icons.radio_button_off,
                              ),
                              onTap: () => setState(() => _member = person.id),
                            )
                          else
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(person.name),
                              value: _members.contains(person.id),
                              onChanged: _busy
                                  ? null
                                  : (v) => setState(
                                      () => v == true
                                          ? _members.add(person.id)
                                          : _members.remove(person.id),
                                    ),
                            ),
                      ],
                    ),
                  ),
                ],
                if (_error != null)
                  Text(
                    context.tr(_error!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: Text(context.tr('Cancel')),
          ),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(
              context.tr(mode == 'chat' ? 'Create group' : 'Apply to draft'),
            ),
          ),
        ],
      ),
    );
  }
}
