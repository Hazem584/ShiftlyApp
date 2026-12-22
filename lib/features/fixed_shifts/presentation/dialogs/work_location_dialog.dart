import 'package:flutter/material.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/work_location_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/dialogs/work_location_dialog_state.dart';

class WorkLocationDialog extends StatefulWidget {
  const WorkLocationDialog({
    super.key,
    required this.repository,
    required this.workspaceId,
    this.existing,
  });
  final WorkLocationRepository repository;
  final String workspaceId;
  final WorkspaceWorkLocation? existing;

  @override
  State<WorkLocationDialog> createState() => WorkLocationDialogState();
}
