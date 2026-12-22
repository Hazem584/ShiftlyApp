import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/auth/domain/entities/workspace_role.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';
import 'package:shiftly/features/holidays/domain/holidays_repository.dart';

import 'holidays_screen.dart';
import 'holidays_screen_actions.dart';
import 'holidays_screen_view_builder.dart';

class HolidaysScreenState extends State<HolidaysScreen> {
  bool _loading = true, _busy = false, _initialized = false;
  String? _error, _loadedWorkspaceId;
  HolidayPolicyModel _policy = defaultHolidayPolicy;
  List<PublicHolidayModel> _holidays = const [];
  HolidaysRepository? get _repo => getIt.isRegistered<HolidaysRepository>()
      ? getIt<HolidaysRepository>()
      : null;
  String? get _workspace =>
      context.read<SessionCoordinator?>()?.state.activeMembership?.workspace.id;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = context
        .watch<SessionCoordinator?>()
        ?.state
        .activeMembership
        ?.workspace
        .id;
    if (!_initialized || _loadedWorkspaceId != id) {
      _initialized = true;
      _loadedWorkspaceId = id;
      unawaited(_load(notify: false));
    }
  }

  void _setLoading(bool notify, bool loading, [String? error]) {
    if (notify && mounted) {
      setState(() => (_loading = loading, _error = error));
    } else {
      _loading = loading;
      _error = error;
    }
  }

  Future<void> _load({bool notify = true}) {
    final id = _workspace;
    return fetchHolidaysWithCallbacks(
      refresh: notify,
      repo: _repo,
      workspaceId: id,
      isCurrent: () => mounted && _workspace == id,
      setLoading: (l, [e]) => _setLoading(notify || !l, l, e),
      onLoaded: (d) => setState(
        () => (_policy = d.policy, _holidays = d.holidays, _loading = false),
      ),
    );
  }

  Future<void> _run(
    Future<void> Function(String, HolidaysRepository) a,
    String m,
  ) => runHolidayAction(
    context: context,
    workspaceId: _workspace,
    currentWorkspaceId: () => _workspace,
    repo: _repo,
    busy: _busy,
    setBusy: (v) => setState(() => _busy = v),
    action: a,
    successMessage: m,
    onReload: _load,
  );

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCoordinator?>();
    final role = session?.state.activeMembership?.role;
    return buildHolidaysScreenContent(
      context: context,
      isManager: role == WorkspaceRole.manager,
      loading: _loading,
      busy: _busy,
      error: _error,
      policy: _policy,
      holidays: _holidays,
      workspaceId: () => _workspace,
      onRefresh: _load,
      onChanged: (p) => setState(() => _policy = p),
      run: _run,
    );
  }
}
