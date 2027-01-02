import 'package:flutter/material.dart';
import 'package:shiftly/features/dashboard/domain/repositories/dashboard_repository.dart';

import 'manager_anomaly_radar_body.dart';
import 'manager_anomaly_radar_card.dart';
import 'resolve_dashboard_repository.dart';

class ManagerAnomalyRadarCardState extends State<ManagerAnomalyRadarCard> {
  List<AnomalyRadarItem> _items = const [];
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ManagerAnomalyRadarCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.workspaceId != widget.workspaceId ||
        oldWidget.refreshToken != widget.refreshToken) {
      _load();
    }
  }

  Future<void> _load() async {
    final generation = ++_generation;
    if (widget.workspaceId.isEmpty) return;
    final repo = resolveDashboardRepository(context);
    if (repo == null) return;
    try {
      final result = await repo.getAnomalyRadar(widget.workspaceId);
      if (!mounted || generation != _generation) return;
      setState(() => _items = result);
    } catch (_) {
      // Hide quietly if the pattern radar endpoint is unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: buildAnomalyRadarCard(context, _items),
    );
  }
}
