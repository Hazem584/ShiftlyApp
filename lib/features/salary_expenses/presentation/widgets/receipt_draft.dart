import '../../domain/budget_math.dart';
import '../cubit/salary_expenses_cubit.dart';

class ReceiptDraft {
  ReceiptDraft(this.c);
  final SalaryExpensesCubit c;
  late bool confirm = c.state.cycle!.received != null;
  late String opening = c.state.cycle!.opening.toStringAsFixed(2);
  late String amount = c.state.income.toStringAsFixed(2);
  int version = 0;
  String? error;
  Future<bool> submit(bool carry) async {
    error = null;
    try {
      if (carry) {
        opening = (await c.carry()).toStringAsFixed(2);
        version++;
        return false;
      }
      final cash = parseMoney(opening, zero: true),
          received = parseMoney(amount, zero: true);
      if (cash == null || confirm && received == null) {
        error = 'Invalid value';
        return false;
      }
      if (await c.record(cash, confirm ? received : null)) return true;
      error = c.state.error ?? 'Please try again';
    } catch (_) {
      error = 'Please try again';
    }
    return false;
  }
}
