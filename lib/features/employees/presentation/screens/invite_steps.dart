import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';

import '../cubit/employees_cubit.dart';

Widget inviteSteps(
  BuildContext d,
  int step,
  Map<String, dynamic> data,
  GlobalKey<FormState> form,
  String? error,
) {
  final email = data['email'] as String,
      title = data['jobTitle'] as String? ?? '';
  Widget pay(String key, String label, int max) => TextFormField(
    initialValue: data[key]?.toString(),
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: d.tr(label)),
    validator: (v) {
      if (v == null || v.trim().isEmpty) {
        data.remove(key);
        return null;
      }
      final value = double.tryParse(v.trim());
      if (value == null || !value.isFinite || value < 0 || value > max) {
        return d.tr('Invalid value');
      }
      data[key] = value;
      return null;
    },
  );
  return SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TweenAnimationBuilder<double>(
          duration: motionDuration(d, 200),
          tween: Tween(end: (step + 1) / 4),
          builder: (_, v, _) => LinearProgressIndicator(value: v),
        ),
        const SizedBox(height: 14),
        if (step == 0 || step == 3) Text(email),
        if (step == 1 || step == 3) Text(title.isEmpty ? '—' : title),
        if (step == 2)
          Form(
            key: form,
            child: Column(
              children: [
                pay('monthlySalary', 'Monthly salary', 10000000),
                pay('hourlyRate', 'Overtime hourly rate', 100000),
              ],
            ),
          ),
        if (step == 3)
          for (final k in ['monthlySalary', 'hourlyRate'])
            if (data[k] != null)
              Text(
                '${d.tr(k == "monthlySalary" ? "Monthly salary" : "Overtime hourly rate")} · ${data[k]}',
              ),
        if (error != null) Text(d.tr(error)),
      ],
    ),
  );
}

bool duplicateInvite(BuildContext ctx, EmployeesCubit c, String email) {
  final current = c.state;
  if (current is EmployeesLoaded &&
      (current.pendingInvitations.any((i) => i.email?.toLowerCase() == email) ||
          current.employees.any((e) => e.email?.toLowerCase() == email))) {
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(content: Text(ctx.tr('Already invited or on the team'))),
    );
    return true;
  }
  return false;
}

const invitationSteps = [
  'Employee email',
  'Job title (optional)',
  'Optional pay details',
  'Review invitation',
];
