import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/routing/pending_join_code_store.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/features/auth/presentation/screens/workspace_selection_navigation.dart';
import 'package:shiftly/features/workspaces/presentation/cubit/workspaces_cubit.dart';

class PendingJoinInviteCard extends StatefulWidget {
  const PendingJoinInviteCard({super.key});

  @override
  State<PendingJoinInviteCard> createState() => _PendingJoinInviteCardState();
}

class _PendingJoinInviteCardState extends State<PendingJoinInviteCard> {
  String? _code;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final code = await PendingJoinCodeStore.load();
    if (mounted && code != null) {
      setState(() => _code = code);
    }
  }

  Future<void> _accept() async {
    final code = _code;
    if (code == null || _submitting) return;
    setState(() => _submitting = true);
    final success = await context.read<WorkspacesCubit>().joinByCode(code);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (success) {
      await PendingJoinCodeStore.clear();
      if (!mounted) return;
      openActiveWorkspaceRoute(context);
    } else {
      ToastService.error(
        context,
        message:
            context.read<WorkspacesCubit>().state.failure?.message ??
            'Could not join workspace.',
      );
    }
  }

  Future<void> _decline() async {
    await PendingJoinCodeStore.clear();
    if (mounted) setState(() => _code = null);
  }

  @override
  Widget build(BuildContext context) {
    final code = _code;
    if (code == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    return Card(
      key: const Key('pending-join-invite-card'),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.4),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.group_add_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr('Workspace invite link'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: palette.field,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    code,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('You were invited to join a team as an employee.'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('decline-pending-join-code'),
                    onPressed: _submitting ? null : _decline,
                    child: Text(context.tr('Decline')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    key: const Key('accept-pending-join-code'),
                    onPressed: _submitting ? null : _accept,
                    child: _submitting
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(context.tr('Accept & join')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
