import 'package:flutter/material.dart';

import 'manager_anomaly_radar_card_state.dart';

class ManagerAnomalyRadarCard extends StatefulWidget {
  const ManagerAnomalyRadarCard({
    required this.workspaceId,
    this.refreshToken,
    super.key,
  });

  final String workspaceId;
  final Object? refreshToken;

  @override
  State<ManagerAnomalyRadarCard> createState() =>
      ManagerAnomalyRadarCardState();
}
