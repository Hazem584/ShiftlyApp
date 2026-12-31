import 'package:flutter/material.dart';

import 'dashboard_refresh_state.dart';

class DashboardRefresh extends StatefulWidget {
  const DashboardRefresh({
    super.key,
    required this.child,
    required this.onRefresh,
  });

  final Widget child;
  final RefreshCallback onRefresh;

  @override
  State<DashboardRefresh> createState() => DashboardRefreshState();
}
