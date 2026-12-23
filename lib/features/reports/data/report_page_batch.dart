import 'dart:math' as math;

import 'package:shiftly/features/reports/data/report_page_validator.dart';

/// Fetches pages 2..[totalPages] in bounded parallel batches.
Future<List<T>> fetchRemainingPages<T>(
  int totalPages,
  Future<T> Function(int page) loadPage,
  bool Function() isCurrent, {
  int concurrency = 4,
}) async {
  final results = <T>[];
  for (var start = 2; start <= totalPages; start += concurrency) {
    ReportPageValidator.checkCurrent(isCurrent);
    final end = math.min(start + concurrency - 1, totalPages);
    final batch = await Future.wait([
      for (var page = start; page <= end; page++) loadPage(page),
    ]);
    ReportPageValidator.checkCurrent(isCurrent);
    results.addAll(batch);
  }
  return results;
}
