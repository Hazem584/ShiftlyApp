import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/widgets/app_content_loading.dart';
import 'package:shiftly/features/auth/domain/entities/workspace_role.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';
import 'package:shiftly/features/holidays/domain/holidays_repository.dart';
import 'package:shiftly/features/holidays/presentation/dialogs/create_holiday_dialog.dart';
import 'package:shiftly/features/holidays/presentation/widgets/holiday_policy_card.dart';

class HolidaysScreen extends StatefulWidget {
  const HolidaysScreen({super.key});
  @override
  State<HolidaysScreen> createState() => _HolidaysScreenState();
}

class _HolidaysScreenState extends State<HolidaysScreen> {
  bool _loading = true, _busy = false;
  String? _error;
  HolidayPolicyModel _policy = const HolidayPolicyModel(countryCode: 'EG', holidayDefaultPaid: true, holidayWorkMultiplier: 2.0);
  List<PublicHolidayModel> _holidays = const [];
  HolidaysRepository? get _repo => getIt.isRegistered<HolidaysRepository>() ? getIt<HolidaysRepository>() : null;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final wsId = context.read<SessionCoordinator?>()?.state.activeMembership?.workspace.id;
    final repo = _repo;
    if (wsId == null || repo == null) { setState(() => _loading = false); return; }
    setState(() { _loading = true; _error = null; });
    try {
      final data = await repo.list(wsId);
      if (!mounted) return;
      setState(() { _policy = data.policy; _holidays = data.holidays; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = ApiErrorParser.parse(e).message; });
    }
  }

  Future<void> _run(Future<void> Function(String wsId, HolidaysRepository repo) action, String okMsg) async {
    final wsId = context.read<SessionCoordinator?>()?.state.activeMembership?.workspace.id;
    final repo = _repo;
    if (wsId == null || repo == null) return;
    setState(() => _busy = true);
    try {
      await action(wsId, repo);
      if (!mounted) return;
      ToastService.success(context, message: okMsg);
      await _load();
    } catch (e) {
      if (mounted) ToastService.error(context, message: ApiErrorParser.parse(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isManager = context.watch<SessionCoordinator?>()?.state.activeMembership?.role == WorkspaceRole.manager;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Public holidays'))),
      floatingActionButton: isManager ? FloatingActionButton.extended(
        backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Theme.of(context).colorScheme.onPrimary,
        onPressed: _busy ? null : () async {
          final res = await showCreateHolidayDialog(context, defaultPaid: _policy.holidayDefaultPaid, defaultMultiplier: _policy.holidayWorkMultiplier);
          if (res != null && mounted) await _run((wsId, r) => r.create(wsId, name: res.name, date: res.date, isPaid: res.isPaid, workPayMultiplier: res.workPayMultiplier), 'Public holiday added.');
        },
        icon: const Icon(Icons.event_available_outlined), label: Text(context.tr('Add holiday')),
      ) : null,
      body: _loading ? const Padding(padding: EdgeInsets.all(24), child: AppContentLoading(rows: 4))
          : _error != null ? Center(child: FilledButton(onPressed: _load, child: Text(context.tr('Retry'))))
          : ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 96), children: [
              if (isManager) ...[
                HolidayPolicyCard(
                  policy: _policy, busy: _busy, onChanged: (p) => setState(() => _policy = p),
                  onSave: () => _run((wsId, r) => r.updatePolicy(wsId, _policy), 'Holiday policy updated.'),
                  onImport: () => _run((wsId, r) => r.importPresets(wsId, countryCode: _policy.countryCode), 'Official holidays imported.'),
                ),
                const SizedBox(height: 16),
              ],
              for (final h in _holidays) Card(
                child: ListTile(
                  leading: const Icon(Icons.celebration_outlined), title: Text(h.name),
                  subtitle: Text('${h.date} · ${context.tr(h.isPaid ? 'Paid holiday' : 'Unpaid holiday')} · ${h.workPayMultiplier}x'),
                  trailing: isManager ? IconButton(icon: const Icon(Icons.delete_outline), onPressed: _busy ? null : () => _run((wsId, r) => r.remove(wsId, h.id), 'Holiday deleted.')) : null,
                ),
              ),
            ]),
    );
  }
}
