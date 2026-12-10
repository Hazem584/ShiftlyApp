import 'package:flutter/material.dart';
import 'package:shiftly/features/rbac/domain/entities/custom_role.dart';
import 'package:shiftly/features/rbac/domain/entities/rbac_catalog.dart';

import 'role_editor_screen_state.dart';

class RoleEditorScreen extends StatefulWidget {
  const RoleEditorScreen({
    required this.workspaceId,
    required this.catalog,
    this.existingRole,
    super.key,
  });

  final String workspaceId;
  final RbacCatalog catalog;
  final CustomRole? existingRole;

  @override
  State<RoleEditorScreen> createState() => RoleEditorScreenState();
}
