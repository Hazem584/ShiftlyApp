import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/field_tracking/domain/repositories/field_tracking_repository.dart';

import 'manager_live_field_map_screen.dart';
import 'manager_live_field_map_view.dart';

class ManagerLiveFieldMapState extends State<ManagerLiveFieldMapScreen> {
  List<LiveFieldEmployee> _employees = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => (_loading = true, _error = null));
    try {
      final list = await context.read<FieldTrackingRepository>().getLiveMap(
        widget.workspaceId,
      );
      if (!mounted) return;
      setState(() {
        _employees = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = context.tr('Could not load live field map.');
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.tr('Live field map')),
      actions: [
        IconButton(
          tooltip: context.tr('Refresh'),
          onPressed: _loading ? null : _load,
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(child: Text(_error!))
        : _employees.isEmpty
        ? Center(child: Text(context.tr('No field employees on shift now.')))
        : buildLiveFieldMapBody(context, _employees),
  );
}
