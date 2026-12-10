import 'package:flutter/widgets.dart';

import 'rbac_access_context.dart';

class PermissionGate extends StatelessWidget {
  const PermissionGate({
    required this.permission,
    required this.child,
    this.fallbackManager = false,
    this.fallback = const SizedBox.shrink(),
    super.key,
  });

  final String permission;
  final bool fallbackManager;
  final Widget child;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    return context.can(permission, fallbackManager: fallbackManager)
        ? child
        : fallback;
  }
}
