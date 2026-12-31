import 'package:flutter/material.dart';

import 'day_filter_state.dart';

class DayFilter extends StatefulWidget {
  const DayFilter({required this.builder, super.key});
  final Widget Function(int?, ValueChanged<int?>) builder;
  @override
  State<DayFilter> createState() => DayFilterState();
}
