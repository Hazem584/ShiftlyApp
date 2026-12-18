import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/hub_section_navigation.dart';
import 'package:shiftly/core/widgets/keep_alive_tab.dart';
import 'package:shiftly/features/tasks/application/tasks_cubit.dart';
import 'package:shiftly/features/tasks/presentation/tasks_screen.dart';
import 'package:shiftly/features/team_work/presentation/widgets/assigned_team_tasks_section.dart';

class ManagerTasksHubScreen extends StatelessWidget {
  const ManagerTasksHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = context.watch<TasksCubit>().scope;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: HubSectionNavigation.backButtonOf(context),
          title: Text(context.tr('Tasks')),
          bottom: TabBar(
            tabs: [
              Tab(text: context.tr('Team tasks')),
              Tab(text: context.tr('My personal tasks')),
            ],
          ),
        ),
        body: TabBarView(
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
                          isManager: true,
                        ),
                      ],
                    ),
            ),
            const KeepAliveTab(child: TasksScreen()),
          ],
        ),
      ),
    );
  }
}
