import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/animated_band.dart';

Widget attendanceStrip(
  ColorScheme colors,
  int total,
  List<(String, int, Color)> rates,
) => AnimatedBand([
  for (final (_, count, color) in rates)
    (total > 0 ? count / total : 0.0, color),
], track: colors.outlineVariant);
