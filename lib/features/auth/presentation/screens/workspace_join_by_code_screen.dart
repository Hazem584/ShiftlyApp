import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/widgets/access_screen.dart';
import 'package:shiftly/features/auth/presentation/screens/workspace_selection_navigation.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_join_link.dart';
import 'package:shiftly/features/workspaces/presentation/cubit/workspaces_cubit.dart';

class WorkspaceJoinByCodeScreen extends StatefulWidget {
  const WorkspaceJoinByCodeScreen({this.initialCode, super.key});

  final String? initialCode;

  @override
  State<WorkspaceJoinByCodeScreen> createState() =>
      _WorkspaceJoinByCodeScreenState();
}

class _WorkspaceJoinByCodeScreenState extends State<WorkspaceJoinByCodeScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _code = TextEditingController(
    text: extractWorkspaceJoinCode(widget.initialCode ?? ''),
  );
  final _jobTitle = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _code.dispose();
    _jobTitle.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || _form.currentState?.validate() != true) return;
    final normalizedCode = extractWorkspaceJoinCode(_code.text);
    if (normalizedCode.isEmpty) return;
    setState(() => _submitting = true);
    final title = _jobTitle.text.trim();
    final success = await context.read<WorkspacesCubit>().joinByCode(
      normalizedCode,
      jobTitle: title.isEmpty ? null : title,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (success) {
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

  @override
  Widget build(BuildContext context) => AccessScreen(
    title: 'Join with workspace code',
    actions: [
      FilledButton(
        key: const Key('join-workspace-by-code-submit'),
        onPressed: _submitting ? null : _submit,
        child: _submitting
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(context.tr('Join workspace')),
      ),
    ],
    children: [
      Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(
                'Enter the workspace code or paste the invite link shared by your manager.',
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              key: const Key('workspace-join-code-field'),
              controller: _code,
              enabled: !_submitting,
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              enableSuggestions: false,
              validator: (v) =>
                  extractWorkspaceJoinCode(v ?? '').length >= 4
                      ? null
                      : context.tr('Enter a valid workspace code'),
              decoration: InputDecoration(
                labelText: context.tr('Workspace code or link'),
                prefixIcon: const Icon(Icons.qr_code_rounded),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('workspace-join-job-title-field'),
              controller: _jobTitle,
              enabled: !_submitting,
              maxLength: 120,
              decoration: InputDecoration(
                labelText: context.tr('Job title (optional)'),
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
