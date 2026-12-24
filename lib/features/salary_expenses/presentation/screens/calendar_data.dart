import '../../domain/salary_expense.dart';
import '../cubit/salary_expenses_cubit.dart';

typedef CalendarData = ({
  SalaryExpensesState current,
  SalaryExpensesState next,
  List<SalaryExpense> items,
  List<Map<String, dynamic>> forecast,
});
