import 'package:flutter/material.dart';

import 'manager_anomaly_radar_card.dart';
import 'manager_copilot_entry_card.dart';
import 'manager_labor_radar_card.dart';

Widget buildManagerRadarCards({
  required String workspaceId,
  required Object? refreshToken,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    ManagerLaborRadarCard(workspaceId: workspaceId, refreshToken: refreshToken),
    ManagerAnomalyRadarCard(
      workspaceId: workspaceId,
      refreshToken: refreshToken,
    ),
    ManagerCopilotEntryCard(workspaceId: workspaceId),
  ],
);
