import 'package:flutter/material.dart';

import 'manager_departments_overview_card_state.dart';

class ManagerDepartmentsOverviewCard extends StatefulWidget {
  const ManagerDepartmentsOverviewCard({required this.workspaceId, super.key});

  final String workspaceId;

  @override
  State<ManagerDepartmentsOverviewCard> createState() =>
      ManagerDepartmentsOverviewCardState();
}
