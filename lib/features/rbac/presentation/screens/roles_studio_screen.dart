import 'package:flutter/material.dart';

import 'roles_studio_screen_state.dart';

class RolesStudioScreen extends StatefulWidget {
  const RolesStudioScreen({required this.workspaceId, super.key});

  final String workspaceId;

  @override
  State<RolesStudioScreen> createState() => RolesStudioScreenState();
}
