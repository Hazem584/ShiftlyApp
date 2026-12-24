import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'book_cubit.dart';

Widget pickValue(
  BuildContext ctx,
  String title,
  String current,
  List<String> options,
  ValueChanged<String> change,
) => DropdownButtonFormField<String>(
  key: ValueKey((title, current)),
  initialValue: current,
  isExpanded: true,
  decoration: InputDecoration(labelText: ctx.tr(title)),
  items: [
    for (final option in options)
      DropdownMenuItem(value: option, child: Text(ctx.tr(option))),
  ],
  onChanged: (v) => change(v!),
);
Widget dateField(
  BuildContext ctx,
  String title,
  String value,
  ValueChanged<String> change,
) => OutlinedButton.icon(
  icon: const Icon(Icons.calendar_month_outlined),
  label: Text('${ctx.tr(title)}   $value'),
  onPressed: () async {
    final d = await showDatePicker(
      context: ctx,
      initialDate: DateTime.tryParse(value) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2099, 12, 31),
    );
    if (d != null && ctx.mounted) change(dayKey(d));
  },
);
Widget numberField(
  BuildContext ctx,
  PayData r,
  String field,
  String label,
  VoidCallback update, {
  int? max,
  int min = 1,
}) {
  num? parse(String value) {
    var v = value.trim().replaceAll('٫', '.');
    for (var i = 0; i < 10; i++) {
      v = v.replaceAll('٠١٢٣٤٥٦٧٨٩'[i], '$i');
    }
    return max == null ? double.tryParse(v) : int.tryParse(v);
  }

  return TextFormField(
    key: ValueKey(field),
    initialValue: r[field].toString(),
    keyboardType: TextInputType.numberWithOptions(decimal: max == null),
    decoration: InputDecoration(labelText: ctx.tr(label)),
    validator: (v) {
      final n = parse(v ?? '');
      return n == null ||
              !n.isFinite ||
              n < (max == null && min == 1 ? 0.01 : min) ||
              n > (max ?? 9999999)
          ? ctx.tr('Invalid value')
          : null;
    },
    onChanged: (v) {
      final n = parse(v);
      if (n != null && n.isFinite && n >= 0) {
        r[field] = n;
        update();
      }
    },
  );
}
