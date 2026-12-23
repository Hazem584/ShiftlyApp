import 'package:flutter/material.dart';

import '../cubit/salary_expenses_cubit.dart';
import 'timeline_state.dart';

class Timeline extends StatefulWidget {
  const Timeline(this.c, {super.key});
  final SalaryExpensesCubit c;
  @override
  State<Timeline> createState() => TimelineState();
}
