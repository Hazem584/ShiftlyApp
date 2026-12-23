import 'package:flutter/material.dart';

import 'payroll_period_lock_card_state.dart';

class PayrollPeriodLockCard extends StatefulWidget {
  const PayrollPeriodLockCard({
    required this.workspaceId,
    required this.onChanged,
    super.key,
  });
  final String workspaceId;
  final VoidCallback onChanged;

  @override
  State<PayrollPeriodLockCard> createState() => PayrollPeriodLockCardState();
}
