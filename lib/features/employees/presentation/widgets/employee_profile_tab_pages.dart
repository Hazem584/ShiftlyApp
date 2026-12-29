import 'package:flutter/material.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/core/widgets/keep_alive_tab.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_compensation_card.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_documents_section.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_overview_tab.dart';
import 'package:shiftly/features/employees/presentation/widgets/employee_schedule_cards.dart';

import 'team_month_page.dart';

List<Widget> buildEmployeeProfilePages(
  BuildContext context, {
  required Employee employee,
  required String workspaceId,
  required String membershipId,
  required String timezone,
  required bool active,
}) => [
  KeepAliveTab(
    child: EmployeeOverviewTab(
      employee: employee,
      workspaceId: workspaceId,
      membershipId: membershipId,
    ),
  ),
  _keepAliveList([
    EmployeeCompensationCard(
      employee: employee,
      workspaceId: workspaceId,
      membershipId: membershipId,
      canEdit: active,
    ),
  ]),
  _keepAliveList(
    buildEmployeeScheduleCards(
      context,
      employee: employee,
      workspaceId: workspaceId,
      membershipId: membershipId,
      timezone: timezone,
      canEdit: active,
    ),
  ),
  _keepAliveList([
    EmployeeDocumentsSection(
      workspaceId: workspaceId,
      membershipId: membershipId,
    ),
  ]),
  for (final activity in [false, true])
    KeepAliveTab(child: TeamMonthPage(activity)),
];

Widget _keepAliveList(List<Widget> children) => KeepAliveTab(
  child: ListView(
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
    children: children,
  ),
);
