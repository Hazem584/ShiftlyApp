import 'package:flutter/material.dart';

import 'manager_labor_radar_card_state.dart';

class ManagerLaborRadarCard extends StatefulWidget {
  const ManagerLaborRadarCard({
    required this.workspaceId,
    this.refreshToken,
    super.key,
  });

  final String workspaceId;
  final Object? refreshToken;

  @override
  State<ManagerLaborRadarCard> createState() => ManagerLaborRadarCardState();
}
