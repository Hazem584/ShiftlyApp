import 'package:flutter/material.dart';

import 'budget_guard_state.dart';
import 'budget_preferences.dart';

class BudgetGuard extends StatefulWidget {
  const BudgetGuard(this.settings, this.child, {super.key});
  final BudgetPreferences settings;
  final Widget child;
  @override
  State<BudgetGuard> createState() => BudgetGuardState();
}
