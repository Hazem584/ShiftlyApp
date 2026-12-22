import 'package:flutter/material.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/payroll/domain/payroll_models.dart';

List<PayrollEntry> filterManagerPayrollEntries(
  List<PayrollEntry> entries,
  String filter,
) {
  return entries.where((e) {
    if (filter == 'ALL') return true;
    if (filter == 'PENDING') return e.status == 'PENDING';
    return e.kind == filter;
  }).toList();
}

Future<bool> runPayrollMutation({
  required BuildContext context,
  required Future<void> Function() action,
  required void Function(bool) setBusy,
  required void Function() onInvalidate,
  required Future<void> Function() onReload,
}) async {
  setBusy(true);
  try {
    await action();
    if (!context.mounted) return false;
    onInvalidate();
    await onReload();
    return true;
  } catch (e) {
    if (context.mounted) {
      ToastService.error(context, message: ApiErrorParser.parse(e).message);
    }
    return false;
  } finally {
    if (context.mounted) setBusy(false);
  }
}

Future<void> openManagerPayrollDialog({
  required BuildContext context,
  required Widget dialog,
  required void Function() onInvalidate,
  required Future<void> Function() onReload,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => dialog,
  );
  if (saved == true && context.mounted) {
    onInvalidate();
    await onReload();
  }
}
