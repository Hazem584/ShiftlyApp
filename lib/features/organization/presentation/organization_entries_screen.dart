import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/session/session_state.dart';
import 'package:shiftly/core/utils/workspace_time.dart';
import 'package:shiftly/features/organization/domain/organization_models.dart';

import 'organization_action_dialog.dart';
import 'organization_entries_cubit.dart';
import 'organization_reason_dialog.dart';

class OrganizationEntriesScreen extends StatefulWidget {
  const OrganizationEntriesScreen({
    required this.snapshot,
    required this.person,
    required this.workspaceId,
    super.key,
  });
  final OrganizationSnapshot snapshot;
  final OrganizationPerson person;
  final String workspaceId;
  @override
  State<OrganizationEntriesScreen> createState() =>
      _OrganizationEntriesScreenState();
}

class _OrganizationEntriesScreenState extends State<OrganizationEntriesScreen> {
  String _value(BuildContext context, String value) {
    final time = value.contains('T') ? DateTime.tryParse(value) : null;
    final zone =
        context
            .read<SessionCoordinator>()
            .state
            .activeMembership
            ?.workspace
            .timezone ??
        'Etc/UTC';
    return time == null
        ? value
        : WorkspaceTime.dateTime(
            time,
            zone,
            locale: Localizations.localeOf(context).toString(),
          );
  }

  late final OrganizationEntriesCubit _cubit;
  @override
  void initState() {
    super.initState();
    _cubit = getIt<OrganizationEntriesCubit>()
      ..bind(widget.workspaceId, widget.snapshot, widget.person);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<SessionCoordinator, SessionState>(
    listener: (context, state) {
      final m = state.activeMembership;
      if (m?.workspace.id != widget.workspaceId ||
          m?.id != widget.snapshot.actorId) {
        _cubit.invalidate();
        Navigator.maybePop(context);
      }
    },
    child: Scaffold(
      appBar: AppBar(title: Text(widget.person.name)),
      body: BlocBuilder<OrganizationEntriesCubit, OrganizationEntriesState>(
        bloc: _cubit,
        builder: (context, state) => RefreshIndicator(
          onRefresh: _cubit.load,
          child: ListView(
            padding: const EdgeInsets.all(20),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              if (_cubit.sections.isEmpty)
                Text(context.tr('No delegated actions in this scope')),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final section in _cubit.sections)
                    ChoiceChip(
                      label: Text(context.tr(section)),
                      selected: section == state.section,
                      onSelected: state.busy || state.loading
                          ? null
                          : (_) => _cubit.select(section),
                    ),
                ],
              ),
              if (_cubit.canSubmit(state.section))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: FilledButton.icon(
                    onPressed: state.busy || state.loading
                        ? null
                        : () => showDialog<void>(
                            context: context,
                            builder: (_) => OrganizationActionDialog(
                              cubit: _cubit,
                              section: state.section,
                              person: widget.person,
                            ),
                          ),
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(
                      context.tr(switch (state.section) {
                        'profile' => 'Edit employee',
                        'payroll' => 'Create payroll adjustment',
                        _ => 'Assign shift template',
                      }),
                    ),
                  ),
                ),
              if (state.loading) const LinearProgressIndicator(),
              if (state.failure != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    '${context.tr(state.failure!.message)}${state.failure!.requestId == null ? '' : ' · ${state.failure!.requestId}'}',
                  ),
                ),
              if (!state.loading && state.entries.isEmpty)
                Text(context.tr('No records')),
              for (final entry in state.entries)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          context.tr(entry.status),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        for (final field in entry.fields)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              '${context.tr(field.$1)}: ${_value(context, field.$2)}',
                            ),
                          ),
                        if (_cubit.mayReview(entry))
                          Wrap(
                            spacing: 12,
                            children: [
                              TextButton(
                                onPressed: state.busy || state.loading
                                    ? null
                                    : () async {
                                        final ok = await showDialog<bool>(
                                          context: context,
                                          builder: (c) => AlertDialog(
                                            title: Text(
                                              context.tr(
                                                'Approve this request?',
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(c, false),
                                                child: Text(
                                                  context.tr('Cancel'),
                                                ),
                                              ),
                                              FilledButton(
                                                onPressed: () =>
                                                    Navigator.pop(c, true),
                                                child: Text(
                                                  context.tr('Approve'),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (ok == true && mounted) {
                                          await _cubit.review(
                                            entry,
                                            true,
                                            null,
                                          );
                                        }
                                      },
                                child: Text(context.tr('Approve')),
                              ),
                              TextButton(
                                onPressed: state.busy || state.loading
                                    ? null
                                    : () async {
                                        final reason = await showDialog<String>(
                                          context: context,
                                          builder: (_) =>
                                              const OrganizationReasonDialog(),
                                        );
                                        if (reason != null && mounted) {
                                          await _cubit.review(
                                            entry,
                                            false,
                                            reason,
                                          );
                                        }
                                      },
                                child: Text(context.tr('Reject')),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              if (state.hasMore)
                TextButton(
                  onPressed: state.busy || state.loading
                      ? null
                      : () => _cubit.load(more: true),
                  child: Text(context.tr('Load more')),
                ),
              if (state.failure != null)
                TextButton(
                  onPressed: state.busy || state.loading ? null : _cubit.load,
                  child: Text(context.tr('Retry')),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
