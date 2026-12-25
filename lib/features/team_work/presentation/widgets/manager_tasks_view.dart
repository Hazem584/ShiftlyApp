import 'package:flutter/material.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/presentation/cubit/work_feed_cubit.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_tasks_view_state.dart';

class ManagerTasksView extends StatefulWidget {
  const ManagerTasksView({
    super.key,
    required this.cubit,
    required this.workspaceId,
    required this.timezone,
    required this.onReviewed,
  });

  final WorkFeedCubit<WorkTask> cubit;
  final String workspaceId;
  final String timezone;
  final VoidCallback onReviewed;

  @override
  State<ManagerTasksView> createState() => ManagerTasksViewState();
}
