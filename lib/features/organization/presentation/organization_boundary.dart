import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/session/session_state.dart';

import 'organization_cubit.dart';
import 'organization_screen.dart';

class OrganizationBoundary extends StatefulWidget {
  const OrganizationBoundary({super.key});
  @override
  State<OrganizationBoundary> createState() => _OrganizationBoundaryState();
}

class _OrganizationBoundaryState extends State<OrganizationBoundary> {
  late final OrganizationCubit _cubit;
  @override
  void initState() {
    super.initState();
    _cubit = getIt<OrganizationCubit>();
    _bind(context.read<SessionCoordinator>().state);
  }

  void _bind(SessionState state) {
    final m = state.activeMembership;
    _cubit.bind(m?.workspace.id, m?.id);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _cubit,
    child: BlocListener<SessionCoordinator, SessionState>(
      listener: (_, s) => _bind(s),
      child: const OrganizationScreen(),
    ),
  );
}
