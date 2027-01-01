import 'package:flutter/material.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/work_location_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/dialogs/work_location_dialog.dart';

Future<bool> showWorkLocationEditor(
  BuildContext context, {
  required WorkLocationRepository repository,
  required String workspaceId,
  WorkspaceWorkLocation? existing,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => WorkLocationDialog(
      repository: repository,
      workspaceId: workspaceId,
      existing: existing,
    ),
  );
  return saved == true;
}

Future<void> runWorkLocationMutation(
  BuildContext context, {
  required Future<void> Function() action,
  required bool Function() isAlive,
  required ValueChanged<bool> setBusy,
  required ValueChanged<String?> setError,
  required String Function(Object error) parseError,
}) async {
  setBusy(true);
  setError(null);
  try {
    await action();
  } catch (e) {
    if (isAlive()) setError(parseError(e));
  } finally {
    if (context.mounted) setBusy(false);
  }
}

Future<(WorkspaceAttendancePolicies, List<WorkspaceWorkLocation>)>
fetchWorkLocationBundle(WorkLocationRepository repo, String workspaceId) async {
  final res = await Future.wait([
    repo.getAntiFraudPolicies(workspaceId),
    repo.list(workspaceId),
  ]);
  return (
    res[0] as WorkspaceAttendancePolicies,
    res[1] as List<WorkspaceWorkLocation>,
  );
}
