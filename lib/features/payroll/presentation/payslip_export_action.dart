import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';
import 'package:shiftly/features/reports/domain/report_export.dart';

Future<void> exportPayslipPdf(BuildContext context, PayslipInput input) async {
  final exporter = context.read<PayslipExporter?>();
  final delivery = context.read<ReportFileDelivery?>();
  if (exporter == null || delivery == null) return;
  final strings = ReportLabels(
    AppLocalizations.of(context).text,
    isArabic: Localizations.localeOf(context).languageCode == 'ar',
  );
  final box = context.findRenderObject() as RenderBox?;
  final rect = box == null
      ? const Rect.fromLTWH(0, 0, 1, 1)
      : box.localToGlobal(Offset.zero) & box.size;
  try {
    final file = await exporter.createPayslip(input, strings: strings);
    if (!context.mounted) return;
    await delivery.deliver(
      file,
      origin: ReportShareOrigin(rect.left, rect.top, rect.width, rect.height),
      isCurrent: () => context.mounted,
    );
  } catch (_) {
    if (context.mounted) {
      ToastService.error(
        context,
        message: 'Unable to export report. Try again.',
      );
    }
  }
}
