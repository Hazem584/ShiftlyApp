import 'package:flutter/material.dart';

import 'manager_live_field_map_state.dart';

class ManagerLiveFieldMapScreen extends StatefulWidget {
  const ManagerLiveFieldMapScreen({required this.workspaceId, super.key});

  final String workspaceId;

  @override
  State<ManagerLiveFieldMapScreen> createState() => ManagerLiveFieldMapState();
}
