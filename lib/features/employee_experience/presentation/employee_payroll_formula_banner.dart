import 'package:flutter/material.dart';

class EmployeePayrollFormulaBanner extends StatelessWidget {
  const EmployeePayrollFormulaBanner({
    super.key,
    required this.formula,
    required this.tint,
  });

  final String formula;
  final Color tint;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: tint.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Text(
        formula,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: tint, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
