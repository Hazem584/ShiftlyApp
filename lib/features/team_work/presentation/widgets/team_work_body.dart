import 'package:flutter/material.dart';
import 'package:shiftly/features/team_work/domain/team_work_repository.dart';

import 'team_work_body_state.dart';

class TeamWorkBody extends StatefulWidget {
  const TeamWorkBody({
    super.key,
    required this.workspaceId,
    required this.timezone,
    required this.manager,
    required this.initialTab,
    required this.repository,
  });
  final String workspaceId, timezone, initialTab;
  final bool manager;
  final TeamWorkRepository repository;
  @override
  State<TeamWorkBody> createState() => TeamWorkBodyState();
}
