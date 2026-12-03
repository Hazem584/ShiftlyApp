import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/organization/domain/organization_models.dart';

import 'organization_cubit.dart';
import 'organization_editor_dialog.dart';
import 'organization_entries_screen.dart';
import 'organization_state.dart';

class OrganizationScreen extends StatelessWidget {
  const OrganizationScreen({super.key});
  void _edit(
    BuildContext context,
    String mode, {
    OrganizationDepartment? department,
    OrganizationRole? role,
  }) => showDialog<void>(
    context: context,
    builder: (_) => OrganizationEditorDialog(
      cubit: context.read<OrganizationCubit>(),
      mode: mode,
      department: department,
      role: role,
    ),
  );
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<OrganizationCubit, OrganizationState>(
    builder: (context, state) {
      final cubit = context.read<OrganizationCubit>();
      if (state is! OrganizationLoaded) {
        return Scaffold(
          appBar: AppBar(title: Text(context.tr('Organization'))),
          body: Center(
            child: state is OrganizationFailed
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(context.tr(state.failure.message)),
                      if (state.failure.requestId != null)
                        Text(state.failure.requestId!),
                      TextButton(
                        onPressed: cubit.load,
                        child: Text(context.tr('Retry')),
                      ),
                    ],
                  )
                : const CircularProgressIndicator(),
          ),
        );
      }
      final draft = state.draft;
      final manager = state.snapshot.canManage;
      return PopScope(
        canPop: !state.dirty && !state.saving,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop || state.saving) return;
          final discard = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: Text(context.tr('Discard unsaved changes?')),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: Text(context.tr('Cancel')),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: Text(context.tr('Discard')),
                ),
              ],
            ),
          );
          if (discard == true && context.mounted) {
            await cubit.load();
            if (context.mounted) Navigator.pop(context);
          }
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(context.tr('Organization')),
            actions: [
              IconButton(
                tooltip: context.tr('Refresh'),
                onPressed: state.saving || state.dirty ? null : cubit.load,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                context.tr('Departments, roles and scoped authority'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(
                context.tr(
                  'Personal attendance stays with the same membership, even when someone leads several teams.',
                ),
              ),
              if (state.failure != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    '${context.tr(state.failure!.message)}${state.failure!.requestId == null ? '' : ' · ${state.failure!.requestId}'}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              if (state.notice != null) Text(context.tr(state.notice!)),
              const SizedBox(height: 20),
              Text(
                context.tr('Departments'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final department in draft.departments)
                Card(
                  child: ListTile(
                    title: Text(department.name),
                    subtitle: Text(
                      '${department.memberIds.length} · ${draft.departments.where((d) => d.id == department.parentId).firstOrNull?.name ?? context.tr('Company level')}',
                    ),
                    onTap: manager && !state.saving
                        ? () => _edit(
                            context,
                            'department',
                            department: department,
                          )
                        : null,
                  ),
                ),
              if (manager)
                TextButton.icon(
                  onPressed: state.saving
                      ? null
                      : () => _edit(context, 'department'),
                  icon: const Icon(Icons.add),
                  label: Text(context.tr('Add department')),
                ),
              const SizedBox(height: 20),
              Text(
                context.tr('Roles and permissions'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final role in draft.roles)
                Card(
                  child: ListTile(
                    title: Text(role.name),
                    subtitle: Text(
                      role.permissions.map(context.tr).join(' · '),
                    ),
                    onTap: manager && !state.saving
                        ? () => _edit(context, 'role', role: role)
                        : null,
                  ),
                ),
              if (manager)
                TextButton.icon(
                  onPressed: state.saving ? null : () => _edit(context, 'role'),
                  icon: const Icon(Icons.add),
                  label: Text(context.tr('Add role')),
                ),
              const SizedBox(height: 20),
              Text(
                context.tr('Assigned authority'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final grant in draft.grants)
                Card(
                  child: ListTile(
                    title: Text(
                      '${state.snapshot.people.where((p) => p.id == grant.membershipId).firstOrNull?.name ?? context.tr('Workspace member')} · ${draft.roles.where((r) => r.id == grant.roleId).firstOrNull?.name ?? context.tr('Role')}',
                    ),
                    subtitle: Text(
                      '${draft.departments.where((d) => d.id == grant.departmentId).firstOrNull?.name ?? context.tr('Whole company')}${grant.includeDescendants ? ' · ${context.tr('Include child departments')}' : ''}',
                    ),
                    trailing: manager
                        ? IconButton(
                            tooltip: context.tr('Revoke authority'),
                            onPressed: state.saving
                                ? null
                                : () async {
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (c) => AlertDialog(
                                        title: Text(
                                          context.tr('Revoke authority?'),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(c, false),
                                            child: Text(context.tr('Cancel')),
                                          ),
                                          FilledButton(
                                            onPressed: () =>
                                                Navigator.pop(c, true),
                                            child: Text(context.tr('Revoke')),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirmed == true) {
                                      cubit.revoke(grant.id);
                                    }
                                  },
                            icon: const Icon(Icons.remove_circle_outline),
                          )
                        : null,
                  ),
                ),
              if (manager)
                TextButton.icon(
                  onPressed: state.saving || draft.roles.isEmpty
                      ? null
                      : () => _edit(context, 'grant'),
                  icon: const Icon(Icons.person_add_alt),
                  label: Text(context.tr('Assign authority')),
                ),
              const SizedBox(height: 20),
              Text(
                context.tr('People and operations'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              for (final person in state.snapshot.people)
                ListTile(
                  title: Text(person.name),
                  subtitle: Text(
                    person.jobTitle ?? context.tr('Workspace member'),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: state.saving || state.dirty
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => OrganizationEntriesScreen(
                              snapshot: state.snapshot,
                              person: person,
                              workspaceId: cubit.workspaceId!,
                            ),
                          ),
                        ),
                ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: state.saving || state.dirty
                    ? null
                    : () => _edit(context, 'chat'),
                icon: const Icon(Icons.group_add_outlined),
                label: Text(context.tr('Create team chat')),
              ),
            ],
          ),
          bottomNavigationBar: manager
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton(
                      onPressed: state.dirty && !state.saving
                          ? cubit.save
                          : null,
                      child: Text(
                        context.tr(
                          state.saving ? 'Saving…' : 'Save organization',
                        ),
                      ),
                    ),
                  ),
                )
              : null,
        ),
      );
    },
  );
}
