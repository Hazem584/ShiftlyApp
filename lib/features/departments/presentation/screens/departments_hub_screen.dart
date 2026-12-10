import 'package:flutter/material.dart';

import 'departments_hub_screen_state.dart';

class DepartmentsHubScreen extends StatefulWidget {
  const DepartmentsHubScreen({required this.workspaceId, super.key});

  final String workspaceId;

  @override
  State<DepartmentsHubScreen> createState() => DepartmentsHubScreenState();
}
