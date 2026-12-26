import 'package:flutter/foundation.dart';

enum PayrollBreakdownKind { overtime, lateness, absence, entries }

class EmployeePayrollRow {
  const EmployeePayrollRow({
    required this.label,
    required this.value,
    this.breakdown,
    this.tileKey,
    this.isPositive = false,
    this.isNegative = false,
  });

  final String label;
  final String value;
  final PayrollBreakdownKind? breakdown;
  final Key? tileKey;
  final bool isPositive;
  final bool isNegative;
}
