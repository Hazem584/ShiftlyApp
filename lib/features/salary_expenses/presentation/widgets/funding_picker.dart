import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../../domain/pay_cycle.dart';
import 'budget_draft.dart';

Widget fundingPicker(BuildContext context, BudgetDraft d, VoidCallback update) {
  final c = d.c, auto = cycleOf(d.date, c.payday!);
  final keys = <String>{
    monthKey(c.current),
    monthKey(c.state.cycle!.start),
    for (final i in [-1, 0, 1])
      monthKey(DateTime.utc(auto.year, auto.month + i)),
    ?d.funding,
  };
  return DropdownButtonFormField<String>(
    key: ValueKey(monthKey(auto)),
    initialValue: d.funding ?? '',
    isExpanded: true,
    decoration: InputDecoration(
      labelText: context.tr('Fund first payment from payday'),
    ),
    items: [
      DropdownMenuItem(
        value: '',
        child: Text('${context.tr("Automatic")} • ${isoDay(auto)}'),
      ),
      for (final key in keys.where(
        (k) => k.compareTo('2020-01') >= 0 && k.compareTo('2100-12') <= 0,
      ))
        DropdownMenuItem(
          value: key,
          child: Text(
            isoDay(
              paydayAt(
                int.parse(key.substring(0, 4)),
                int.parse(key.substring(5)),
                c.payday!,
              ),
            ),
          ),
        ),
    ],
    onChanged: (v) {
      d.funding = v == '' ? null : v;
      update();
    },
  );
}
