import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/auth/domain/entities/current_user.dart';

import '../cubit/rbac_access_cubit.dart';

class RbacSessionBinder extends StatelessWidget {
  const RbacSessionBinder({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCoordinator?>();
    final member = session?.state.activeMembership;
    final workspaceId = member?.workspace.id;
    final isManager = member?.role == WorkspaceRole.manager;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      context.read<RbacAccessCubit>().bindWorkspace(
        workspaceId,
        isManagerFallback: isManager,
      );
    });
    return child;
  }
}
