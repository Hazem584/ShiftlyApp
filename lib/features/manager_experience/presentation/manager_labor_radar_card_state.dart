import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';

import 'manager_labor_radar_body.dart';
import 'manager_labor_radar_card.dart';

class ManagerLaborRadarCardState extends State<ManagerLaborRadarCard> {
  LaborRadarData? _data;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ManagerLaborRadarCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.workspaceId != widget.workspaceId ||
        oldWidget.refreshToken != widget.refreshToken) {
      _load();
    }
  }

  Future<void> _load() async {
    final generation = ++_generation;
    if (widget.workspaceId.isEmpty) return;
    DashboardRepository repo;
    try {
      repo = context.read<DashboardRepository>();
    } catch (_) {
      return;
    }
    try {
      final result = await repo.getLaborRadar(widget.workspaceId);
      if (!mounted || generation != _generation) return;
      setState(() => _data = result);
    } catch (_) {
      // Keep the dashboard usable even if the live radar endpoint fails.
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: buildLaborRadarCard(context, data),
    );
  }
}
