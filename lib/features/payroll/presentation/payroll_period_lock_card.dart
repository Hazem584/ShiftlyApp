import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/payroll/domain/payroll_period_lock.dart';
import 'package:shiftly/features/payroll/domain/payroll_period_repository.dart';

class PayrollPeriodLockCard extends StatefulWidget {
  const PayrollPeriodLockCard({required this.workspaceId, required this.onChanged, super.key});
  final String workspaceId;
  final VoidCallback onChanged;

  @override
  State<PayrollPeriodLockCard> createState() => _PayrollPeriodLockCardState();
}

class _PayrollPeriodLockCardState extends State<PayrollPeriodLockCard> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  List<PayrollPeriodLock> _locks = const [];
  bool _busy = false;

  PayrollPeriodRepository? get _repo =>
      getIt.isRegistered<PayrollPeriodRepository>() ? getIt<PayrollPeriodRepository>() : null;

  @override
  void initState() { super.initState(); _load(); }

  @override
  void didUpdateWidget(covariant PayrollPeriodLockCard oldWidget) { super.didUpdateWidget(oldWidget); if (oldWidget.workspaceId != widget.workspaceId) _load(); }

  Future<void> _load() async {
    final repo = _repo;
    if (repo == null) return;
    try {
      final list = await repo.listLocks(widget.workspaceId);
      if (mounted) setState(() => _locks = list);
    } catch (_) {}
  }

  Future<void> _toggleLock(bool currentlyLocked) async {
    final repo = _repo;
    if (repo == null || _busy) return;
    setState(() => _busy = true);
    try {
      if (currentlyLocked) {
        await repo.unlockPeriod(widget.workspaceId, year: _month.year, month: _month.month);
        if (mounted) ToastService.success(context, message: context.tr('Payroll period unlocked'));
      } else {
        final res = await repo.lockPeriod(widget.workspaceId, year: _month.year, month: _month.month);
        if (mounted) ToastService.success(context, message: '${context.tr('Payroll locked')} (${res.notifiedCount})');
      }
      await _load();
      widget.onChanged();
    } catch (e) {
      if (mounted) ToastService.error(context, message: ApiErrorParser.parse(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_repo == null) return const SizedBox.shrink();
    final key = '${_month.year}-${_month.month.toString().padLeft(2, '0')}';
    final lock = _locks.where((l) => l.key == key).firstOrNull;
    final locked = lock != null;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              IconButton(onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)), icon: const Icon(Icons.chevron_left)),
              Expanded(child: Text('${context.tr('Payroll month')}: $key', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700))),
              IconButton(onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)), icon: const Icon(Icons.chevron_right)),
            ]),
            const SizedBox(height: 8),
            if (locked)
              OutlinedButton.icon(
                onPressed: _busy ? null : () => _toggleLock(true),
                icon: const Icon(Icons.lock_open_rounded),
                label: Text('${context.tr('Unlock payroll month')} ($key)'),
              )
            else
              FilledButton.icon(
                onPressed: _busy ? null : () => _toggleLock(false),
                icon: const Icon(Icons.lock_outline_rounded),
                label: Text(context.tr('Lock month & notify employees')),
              ),
          ],
        ),
      ),
    );
  }
}
