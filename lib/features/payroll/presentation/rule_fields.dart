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
  num? min,
  bool hours = false,
  num? limit,
}) {
  num? parse(String value) {
    var v = value.trim().replaceAll('٫', '.');
    for (var i = 0; i < 10; i++) {
      v = v.replaceAll('٠١٢٣٤٥٦٧٨٩'[i], '$i');
    }
    if (hours) {
      final minutes = (double.tryParse(v) ?? double.nan) * 60;
      return minutes.isFinite && (minutes - minutes.round()).abs() < 0.001
          ? minutes.round()
          : null;
    }
    return max == null ? double.tryParse(v) : int.tryParse(v);
  }

  bool valid(num? n) =>
      n != null &&
      n.isFinite &&
      n >= (min ?? (max == null ? 0.01 : 1)) &&
      n <= (limit ?? max ?? 9999999) &&
      (max != null || (n * 100 - (n * 100).round()).abs() < 0.00001);
  return TextFormField(
    key: ValueKey(field),
    initialValue: hours
        ? (r[field] / 60).toStringAsFixed(5).replaceFirst(RegExp(r'\.?0+$'), '')
        : r[field].toString(),
    keyboardType: TextInputType.numberWithOptions(
      decimal: hours || max == null,
    ),
    decoration: InputDecoration(labelText: ctx.tr(label)),
    autovalidateMode: AutovalidateMode.onUserInteraction,
    validator: (v) => valid(parse(v ?? '')) ? null : ctx.tr('Invalid value'),
    onChanged: (v) {
      final n = parse(v);
      if (valid(n)) {
        r[field] = n;
        update();
      }
    },
  );
}
