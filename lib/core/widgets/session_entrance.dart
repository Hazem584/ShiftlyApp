import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/session/session_state.dart';
import 'package:shiftly/core/widgets/role_entrance.dart';

class SessionEntrance extends StatelessWidget {
  const SessionEntrance({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final status = context.select<SessionCoordinator?, SessionStatus?>(
      (session) => session?.state.status,
    );
    return RoleEntrance(status: status, child: child);
  }
}
