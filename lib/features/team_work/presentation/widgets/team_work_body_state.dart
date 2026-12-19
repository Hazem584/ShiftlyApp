import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/hub_section_navigation.dart';
import 'package:shiftly/features/team_work/domain/team_work_models.dart';
import 'package:shiftly/features/team_work/presentation/cubit/work_feed_cubit.dart';
import 'package:shiftly/features/team_work/presentation/widgets/manager_tasks_view.dart';
import 'package:shiftly/features/team_work/presentation/widgets/team_work_corrections_tab.dart';

import 'team_work_body.dart';

class TeamWorkBodyState extends State<TeamWorkBody> {
  late final WorkFeedCubit<WorkTask> _tasks;
  late final WorkFeedCubit<CorrectionRequest> _corrections;
  String? _status;

  void _loadActiveTab() {
    if (widget.initialTab == 'tasks' && widget.manager) {
      _tasks.load();
    } else {
      _corrections.load();
    }
  }

  @override
  void initState() {
    super.initState();
    _tasks = WorkFeedCubit((_) => widget.repository.tasks(widget.workspaceId));
    _corrections = WorkFeedCubit(
      (page) => widget.repository.corrections(
        widget.workspaceId,
        page: page,
        status: _status,
      ),
    );
    _loadActiveTab();
  }

  @override
  void didUpdateWidget(covariant TeamWorkBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) _loadActiveTab();
  }

  @override
  void dispose() {
    _tasks.close();
    _corrections.close();
    super.dispose();
  }

  String _title() => widget.initialTab == 'tasks' && widget.manager
      ? 'Action inbox'
      : (widget.manager ? 'Attendance corrections' : 'My corrections');

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: HubSectionNavigation.backButtonOf(context),
      title: Text(context.tr(_title())),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: switch (widget.initialTab) {
          'tasks' when widget.manager => ManagerTasksView(
            cubit: _tasks,
            workspaceId: widget.workspaceId,
            timezone: widget.timezone,
            onReviewed: _tasks.load,
          ),
          _ => TeamWorkCorrectionsTab(
            cubit: _corrections,
            status: _status,
            timezone: widget.timezone,
            manager: widget.manager,
            onStatusChanged: (value) {
              setState(() => _status = value);
              _corrections.load();
            },
            onReview: (req, approve) => reviewTeamWorkCorrection(
              context: context,
              isMounted: () => mounted,
              request: req,
              approve: approve,
              repository: widget.repository,
              workspaceId: widget.workspaceId,
              timezone: widget.timezone,
              corrections: _corrections,
              tasks: _tasks,
            ),
          ),
        },
      ),
    ),
  );
}
