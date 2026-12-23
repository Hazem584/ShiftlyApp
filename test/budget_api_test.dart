import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/salary_expenses/data/api_salary_expenses_repository.dart';
import 'package:shiftly/features/salary_expenses/domain/budget_info.dart';
import 'package:shiftly/features/salary_expenses/domain/salary_expense_category.dart';
import 'package:shiftly/features/salary_expenses/presentation/cubit/salary_expenses_cubit.dart';
import 'package:shiftly/features/salary_expenses/presentation/widgets/budget_draft.dart';

void main() {
  late Dio dio;
  late ApiSalaryExpensesRepository repo;
  final calls = <RequestOptions>[];
  setUp(() {
    calls.clear();
    dio = Dio();
    repo = ApiSalaryExpensesRepository(dio);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (r, h) {
          calls.add(r);
          final cursor = r.queryParameters['cursor'];
          Json data = {'id': 'e', 'amount': 30, 'month': 1, 'year': 2027};
          if (r.path == '/salary-expenses/copy-previous') {
            data = {'items': [], 'copiedCount': 0};
          } else if (r.path == '/dashboard/me') {
            data = {
              'summary': {'netPayMonth': 3050.22, 'currency': 'EGP'},
              'payrollClosed': true,
            };
          } else if (r.method == 'GET' && r.path == '/salary-expenses') {
            data = {
              'items': [
                for (int i = 0; i < (cursor == null ? 200 : 1); i++)
                  {...data, 'id': '$cursor-$i'},
              ],
              'nextCursor': cursor == null ? 'next' : null,
              'totalExpenses': 6030,
              'paidExpenses': 0,
              'plannedExpenses': 6030,
            };
          }
          h.resolve(
            Response<Json>(requestOptions: r, data: data, statusCode: 200),
          );
        },
      ),
    );
  });
  tearDown(() => dio.close());
  test('loads the complete month, not only the first page', () async {
    final b = await repo.list('w', 2027, 1);
    expect(b.items.length, 201);
    expect(b.totalExpenses, 6030);
    expect(calls.last.queryParameters['cursor'], 'next');
  });
  test(
    'requests pay for selected period and distinguishes settled pay',
    () async {
      final result = await repo.salary('w', 2027, 1);
      expect(result.amount, 3050.22);
      expect(result.closed, isTrue);
      expect(calls.single.queryParameters['date'], '2027-01-01');
    },
  );
  test(
    'payment toggles preserve notes but explicit empty notes clear them',
    () async {
      await repo.update('e', isPaid: true);
      expect(calls.last.data, {'isPaid': true});
      await repo.update('e', note: '');
      expect(calls.last.data, {'note': ''});
    },
  );
  test(
    'selected copy, linked savings and scheduled dates are sent to the server',
    () async {
      await repo.copyPrevious('w', 2027, 1, ids: ['x']);
      expect(calls.last.data['ids'], ['x']);
      final c = SalaryExpensesCubit(
        repository: repo,
        workspaceId: 'w',
        year: 2027,
        month: 1,
        netPayable: 0,
        currency: 'EGP',
      );
      addTearDown(c.close);
      await c.load();
      final draft = BudgetDraft(c, null)
        ..date = DateTime.utc(2027, 1, 31)
        ..frequency = 'monthly'
        ..count = '٣'
        ..category = SalaryExpenseCategory.savings
        ..title = 'Goal'
        ..goal = 'g'
        ..amount = '٥٠٫٢٥';
      expect(draft.length, 3);
      expect(await draft.save(), isTrue);
      final data = calls.lastWhere((r) => r.method == 'POST').data;
      expect(data['amount'], 50.25);
      expect(data['occurrences'], 3);
      expect(data['goalId'], 'g');
      expect(data['spentOn'], '2027-01-31');
    },
  );
}
