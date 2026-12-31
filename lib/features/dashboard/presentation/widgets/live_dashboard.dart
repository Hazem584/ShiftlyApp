import 'package:flutter/material.dart';

import 'live_dashboard_state.dart';

class LiveDashboard extends StatefulWidget {
  const LiveDashboard(this.updated, this.zone, {super.key});
  final DateTime updated;
  final String zone;
  @override
  State<LiveDashboard> createState() => LiveDashboardState();
}
