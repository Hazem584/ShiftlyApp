import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/payroll/domain/payroll_period_lock.dart';
import 'package:shiftly/features/payroll/domain/payroll_period_repository.dart';

import 'payroll_period_lock_card.dart';

abstract class PayrollPeriodLockCardActions
    extends State<PayrollPeriodLockCard> {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  List<PayrollPeriodLock> locks = const [];
  bool busy = false;

  PayrollPeriodRepository? get repo =>
      getIt.isRegistered<PayrollPeriodRepository>()
      ? getIt<PayrollPeriodRepository>()
      : null;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(covariant PayrollPeriodLockCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.workspaceId != widget.workspaceId) load();
  }

  Future<void> load() async {
    final repo = this.repo;
    if (repo == null) return;
    try {
      final list = await repo.listLocks(widget.workspaceId);
      if (mounted) setState(() => locks = list);
    } catch (_) {}
  }

  Future<void> toggleLock(bool currentlyLocked) async {
    final repo = this.repo;
    if (repo == null || busy) return;
    setState(() => busy = true);
    try {
      if (currentlyLocked) {
        await repo.unlockPeriod(
          widget.workspaceId,
          year: month.year,
          month: month.month,
        );
        if (mounted) {
          ToastService.success(
            context,
            message: context.tr('Payroll period unlocked'),
          );
        }
      } else {
        final res = await repo.lockPeriod(
          widget.workspaceId,
          year: month.year,
          month: month.month,
        );
        if (mounted) {
          ToastService.success(
            context,
            message: '${context.tr('Payroll locked')} (${res.notifiedCount})',
          );
        }
      }
      await load();
      widget.onChanged();
    } catch (e) {
      if (mounted) {
        ToastService.error(context, message: ApiErrorParser.parse(e).message);
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}
