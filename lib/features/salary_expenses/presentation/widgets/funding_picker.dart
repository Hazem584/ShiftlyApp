import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import '../../domain/budget_math.dart';
import '../../domain/pay_cycle.dart';
import 'budget_draft.dart';

Widget fundingPicker(BuildContext context, BudgetDraft d, VoidCallback update) {
  final c = d.c, auto = c.period(d.date);
  String key(DateTime d) => c.span == null ? monthKey(d) : isoDay(d);
  final keys = <String>{
    key(c.current),
    key(c.state.cycle!.start),
    for (final i in [-1, 0, 1]) key(c.move(auto, i)),
    ?d.funding,
  };
  return DropdownButtonFormField<String>(
    key: ValueKey(key(auto)),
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
        (k) => k.compareTo('2020-01') >= 0 && k.compareTo('2100-12-31') <= 0,
      ))
        DropdownMenuItem(
          value: key,
          child: Text(
            key.length == 10
                ? key
                : isoDay(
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
