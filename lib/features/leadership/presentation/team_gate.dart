import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/widgets/scenes/launch_art.dart';

import '../team_repository_factory.dart';
import 'team_cubit.dart';
import 'team_mode.dart';
import 'team_screen.dart';
import 'team_state.dart';

class TeamGate extends StatelessWidget {
  const TeamGate({super.key, required this.child, this.manager = false});
  final Widget child;
  final bool manager;
  @override
  Widget build(BuildContext context) {
    final m = context.watch<SessionCoordinator?>()?.state.activeMembership;
    if (m == null || !getIt.isRegistered<Dio>()) return child;
    return BlocProvider(
      key: ValueKey((m.workspace.id, m.id)),
      create: (_) =>
          TeamCubit(createTeamRepository(getIt<Dio>(), m.workspace.id, m.id))
            ..start(),
      child: BlocConsumer<TeamCubit, TeamState>(
        listener: (_, state) {
          if (!state.failed) LaunchArt.rememberTeam(state.allowed);
        },
        builder: (context, state) {
          final cubit = context.read<TeamCubit>();
          return PopScope(
            canPop: !state.manage,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && state.manage) cubit.personal();
            },
            child: Material(
              child: Column(
                children: [
                  if (state.allowed) teamMode(context, manager, state),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: state.allowed,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Offstage(
                            offstage: state.manage,
                            child: TickerMode(
                              enabled: !state.manage,
                              child: child,
                            ),
                          ),
                          if (state.manage)
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: Duration(
                                milliseconds:
                                    MediaQuery.disableAnimationsOf(context)
                                    ? 0
                                    : 220,
                              ),
                              builder: (_, v, w) =>
                                  Opacity(opacity: v, child: w),
                              child: TeamScreen(state),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
