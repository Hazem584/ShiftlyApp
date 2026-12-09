import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/auth/domain/entities/workspace_role.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';
import 'package:shiftly/features/holidays/domain/holidays_repository.dart';
import 'package:shiftly/features/holidays/presentation/dialogs/create_holiday_dialog.dart';

import 'holidays_screen.dart';
import 'widgets/holidays_page_content.dart';

class HolidaysScreenState extends State<HolidaysScreen> {
  bool _loading = true, _busy = false;
  String? _error;
  HolidayPolicyModel _policy = const HolidayPolicyModel(
    countryCode: 'EG',
    holidayDefaultPaid: true,
    holidayWorkMultiplier: 2,
  );
  List<PublicHolidayModel> _holidays = const [];
  HolidaysRepository? get _repo => getIt.isRegistered<HolidaysRepository>()
      ? getIt<HolidaysRepository>()
      : null;
  String? get _workspace =>
      context.read<SessionCoordinator?>()?.state.activeMembership?.workspace.id;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = _workspace, repo = _repo;
    if (id == null || repo == null) {
      setState(() => _loading = false);
      return;
    }
    setState(() => (_loading = true, _error = null));
    try {
      final data = await repo.list(id);
      if (mounted && _workspace == id) {
        setState(
          () => (
            _policy = data.policy,
            _holidays = data.holidays,
            _loading = false,
          ),
        );
      }
    } catch (error) {
      if (mounted && _workspace == id) {
        setState(
          () =>
              (_loading = false, _error = ApiErrorParser.parse(error).message),
        );
      }
    }
  }

  Future<void> _run(
    Future<void> Function(String, HolidaysRepository) action,
    String message,
  ) async {
    final id = _workspace, repo = _repo;
    if (_busy || id == null || repo == null) return;
    setState(() => _busy = true);
    try {
      await action(id, repo);
      if (!mounted || _workspace != id) return;
      ToastService.success(context, message: message);
      await _load();
    } catch (error) {
      if (mounted && _workspace == id) {
        ToastService.error(
          context,
          message: ApiErrorParser.parse(error).message,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    final id = _workspace;
    final result = await showCreateHolidayDialog(
      context,
      defaultPaid: _policy.holidayDefaultPaid,
      defaultMultiplier: _policy.holidayWorkMultiplier,
    );
    if (result == null || !mounted || _workspace != id) return;
    await _run(
      (id, repo) => repo.create(
        id,
        name: result.name,
        date: result.date,
        isPaid: result.isPaid,
        workPayMultiplier: result.workPayMultiplier,
      ),
      'Public holiday added.',
    );
  }

  @override
  Widget build(BuildContext context) => HolidaysPageContent(
    isManager:
        context.watch<SessionCoordinator?>()?.state.activeMembership?.role ==
        WorkspaceRole.manager,
    loading: _loading,
    busy: _busy,
    error: _error,
    policy: _policy,
    holidays: _holidays,
    onRefresh: _load,
    onCreate: _create,
    onChanged: (p) => setState(() => _policy = p),
    onSave: () => _run(
      (id, repo) => repo.updatePolicy(id, _policy),
      'Holiday policy updated.',
    ),
    onImport: () => _run(
      (id, repo) => repo.importPresets(id, countryCode: _policy.countryCode),
      'Official holidays imported.',
    ),
    onDelete: (h) =>
        _run((id, repo) => repo.remove(id, h.id), 'Holiday deleted.'),
  );
}
