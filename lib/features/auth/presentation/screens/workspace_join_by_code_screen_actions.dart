import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/routing/pending_join_code_store.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/auth/presentation/screens/workspace_selection_navigation.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_join_link.dart';
import 'package:shiftly/features/workspaces/presentation/cubit/workspaces_cubit.dart';

import 'workspace_join_by_code_screen.dart';

abstract class WorkspaceJoinByCodeScreenActions
    extends State<WorkspaceJoinByCodeScreen> {
  final form = GlobalKey<FormState>();
  late final TextEditingController code = TextEditingController(
    text: extractWorkspaceJoinCode(widget.initialCode ?? ''),
  );
  final jobTitle = TextEditingController();
  bool submitting = false;

  @override
  void initState() {
    super.initState();
    if (code.text.trim().isEmpty) {
      _loadPendingCode();
    }
  }

  Future<void> _loadPendingCode() async {
    final stored = await PendingJoinCodeStore.load();
    if (mounted && stored != null && code.text.trim().isEmpty) {
      code.text = stored;
    }
  }

  @override
  void dispose() {
    code.dispose();
    jobTitle.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (submitting || form.currentState?.validate() != true) return;
    final normalizedCode = extractWorkspaceJoinCode(code.text);
    if (normalizedCode.isEmpty) return;
    setState(() => submitting = true);
    final title = jobTitle.text.trim();
    final success = await context.read<WorkspacesCubit>().joinByCode(
      normalizedCode,
      jobTitle: title.isEmpty ? null : title,
    );
    if (!mounted) return;
    setState(() => submitting = false);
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

  Future<void> decline() async {
    await PendingJoinCodeStore.clear();
    if (!mounted) return;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      openActiveWorkspaceRoute(context);
    }
  }
}
