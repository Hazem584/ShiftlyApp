import 'package:flutter/material.dart';

import 'day_filter.dart';

class DayFilterState extends State<DayFilter> {
  int? selected;
  @override
  Widget build(BuildContext context) => widget.builder(
    selected,
    (day) => setState(() => selected = day == selected ? null : day),
  );
}
