import 'package:flutter/material.dart';

import '../../domain/salary_expense_category.dart';

IconData salaryExpenseCategoryIcon(SalaryExpenseCategory category) =>
    switch (category) {
      SalaryExpenseCategory.housing => Icons.home_outlined,
      SalaryExpenseCategory.bills => Icons.receipt_outlined,
      SalaryExpenseCategory.transport => Icons.directions_bus_outlined,
      SalaryExpenseCategory.food => Icons.restaurant_outlined,
      SalaryExpenseCategory.obligations => Icons.handshake_outlined,
      SalaryExpenseCategory.savings => Icons.savings_outlined,
      SalaryExpenseCategory.other => Icons.category_outlined,
    };
