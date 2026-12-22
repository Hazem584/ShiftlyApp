import 'package:flutter/material.dart';

Widget attendanceStrip(
  ColorScheme colors,
  int total,
  List<(String, int, Color)> rates,
) => ClipRRect(
  borderRadius: BorderRadius.circular(8),
  child: SizedBox(
    height: 10,
    child: Row(
      children: [
        if (total == 0)
          Expanded(
            child: ColoredBox(
              color: colors.outlineVariant,
              child: const SizedBox.expand(),
            ),
          ),
        for (final (_, count, color) in rates)
          if (count > 0)
            Expanded(
              flex: count,
              child: ColoredBox(color: color, child: const SizedBox.expand()),
            ),
      ],
    ),
  ),
);
