import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/keep_alive_tab.dart';
import 'package:shiftly/features/tasks/application/tasks_cubit.dart';
import 'package:shiftly/features/tasks/presentation/tasks_screen.dart';
import 'package:shiftly/features/team_work/presentation/widgets/assigned_team_tasks_section.dart';

class EmployeeTasksScreen extends StatelessWidget {
  const EmployeeTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = context.watch<TasksCubit>().scope;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Material(
                color: Theme.of(context).colorScheme.surface,
                child: TabBar(
                  tabs: [
                    Tab(text: context.tr('Work')),
                    Tab(text: context.tr('Personal')),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    KeepAliveTab(
                      child: scope == null
                          ? const SizedBox.shrink()
                          : ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                AssignedTeamTasksSection(
                                  key: ValueKey(scope),
                                  workspaceId: scope.workspaceId,
                                  isManager: false,
                                ),
                              ],
                            ),
                    ),
                    const KeepAliveTab(child: TasksScreen()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
