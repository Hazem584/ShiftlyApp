import 'package:shiftly/features/reports/domain/report_export.dart';

class TestReportDelivery implements ReportFileDelivery {
  final files = <ReportExportFile>[];
  @override
  Future<void> deliver(
    ReportExportFile file, {
    required ReportShareOrigin origin,
    required bool Function() isCurrent,
  }) async {
    if (isCurrent()) files.add(file);
  }
}
