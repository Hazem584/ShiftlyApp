import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/work_location_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/widgets/work_locations_card.dart';

import 'work_location_editor.dart';
import 'work_locations_section.dart';

class WorkLocationsSectionState extends State<WorkLocationsSection> {
  List<WorkspaceWorkLocation> _locations = [];
  WorkspaceAttendancePolicies _p = const WorkspaceAttendancePolicies();
  bool _loading = true, _busy = false;
  int _gen = 0;
  String? _error;

  bool _alive(int g) => mounted && g == _gen && widget.isCurrent();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final g = ++_gen;
    if (!widget.scope.isManager || !widget.isCurrent()) return;
    setState(() => (_loading = true, _error = null));
    try {
      final (policies, locs) = await fetchWorkLocationBundle(
        widget.repository,
        widget.scope.workspaceId,
      );
      if (!_alive(g)) return;
      _p = policies;
      _locations = locs;
      setState(() => _loading = false);
    } catch (e) {
      if (_alive(g)) {
        setState(
          () => (_error = ApiErrorParser.parse(e).message, _loading = false),
        );
      }
    }
  }

  Future<void> _run(Future<void> Function() action) => _busy
      ? Future.value()
      : runWorkLocationMutation(
          context,
          action: action,
          isAlive: () => _alive(_gen),
          setBusy: (v) => setState(() => _busy = v),
          setError: (e) => setState(() => _error = e),
          parseError: (e) => ApiErrorParser.parse(e).message,
        );

  Future<void> _pol({String? g, String? s, bool? b, bool? l}) => _run(
    () async => _p = await widget.repository.updateAntiFraudPolicies(
      widget.scope.workspaceId,
      geofenceMode: g,
      selfieMode: s,
      deviceBindingEnabled: b,
      selfieLivenessRequired: l,
    ),
  );

  Future<void> _open([WorkspaceWorkLocation? x]) async {
    final ok = await showWorkLocationEditor(
      context,
      repository: widget.repository,
      workspaceId: widget.scope.workspaceId,
      existing: x,
    );
    if (ok && mounted) {
      widget.onChanged?.call();
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) => buildWorkLocationsCard(
    context: context,
    mode: _p.geofenceMode,
    selfieMode: _p.selfieMode,
    deviceBindingEnabled: _p.deviceBindingEnabled,
    selfieLivenessRequired: _p.selfieLivenessRequired,
    locations: _locations,
    loading: _loading,
    busy: _busy,
    error: _error,
    onModeChanged: (m) => _pol(g: m),
    onSelfieModeChanged: (m) => _pol(s: m),
    onDeviceBindingChanged: (v) => _pol(b: v),
    onLivenessChanged: (v) => _pol(l: v),
    onAdd: _open,
    onEdit: _open,
    onArchive: (loc) => _run(() async {
      await widget.repository.archive(widget.scope.workspaceId, loc.id);
      widget.onChanged?.call();
      await _load();
    }),
    onRefresh: _load,
  );
}
