import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';
import 'package:shiftly/features/holidays/domain/holidays_repository.dart';
import 'package:shiftly/features/holidays/presentation/dialogs/create_holiday_dialog.dart';

const defaultHolidayPolicy = HolidayPolicyModel(
  countryCode: 'EG',
  holidayDefaultPaid: true,
  holidayWorkMultiplier: 2,
);

Future<void> runHolidayAction({
  required BuildContext context,
  required String? workspaceId,
  required String? Function() currentWorkspaceId,
  required HolidaysRepository? repo,
  required bool busy,
  required void Function(bool) setBusy,
  required Future<void> Function(String, HolidaysRepository) action,
  required String successMessage,
  required Future<void> Function() onReload,
}) async {
  if (busy || workspaceId == null || repo == null) return;
  setBusy(true);
  try {
    await action(workspaceId, repo);
    if (!context.mounted || currentWorkspaceId() != workspaceId) return;
    ToastService.success(context, message: successMessage);
    await onReload();
  } catch (error) {
    if (context.mounted && currentWorkspaceId() == workspaceId) {
      ToastService.error(context, message: ApiErrorParser.parse(error).message);
    }
  } finally {
    if (context.mounted) setBusy(false);
  }
}

Future<void> createHolidayFlow({
  required BuildContext context,
  required String? workspaceId,
  required String? Function() currentWorkspaceId,
  required HolidayPolicyModel policy,
  required Future<void> Function(
    Future<void> Function(String, HolidaysRepository),
    String,
  )
  run,
}) async {
  final result = await showCreateHolidayDialog(
    context,
    defaultPaid: policy.holidayDefaultPaid,
    defaultMultiplier: policy.holidayWorkMultiplier,
  );
  if (result == null ||
      !context.mounted ||
      currentWorkspaceId() != workspaceId) {
    return;
  }
  await run(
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

final _holidays = Expando<ShortTtlCache<HolidaysOverviewModel>>();

Future<void> fetchHolidaysWithCallbacks({
  bool refresh = false,
  required HolidaysRepository? repo,
  required String? workspaceId,
  required bool Function() isCurrent,
  required void Function(bool loading, [String? error]) setLoading,
  required void Function(HolidaysOverviewModel data) onLoaded,
}) async {
  if (repo == null || workspaceId == null) {
    setLoading(false);
    return;
  }
  setLoading(true);
  try {
    final cache = _holidays[repo] ??= ShortTtlCache(resource: 'holidays');
    if (refresh) cache.clear();
    final id = workspaceId;
    final data = await cache.getOrFetch(id, () => repo.list(id));
    if (isCurrent()) onLoaded(data);
  } catch (error) {
    if (isCurrent()) setLoading(false, ApiErrorParser.parse(error).message);
  }
}
