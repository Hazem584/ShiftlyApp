import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/payroll/domain/payroll_period_lock.dart';
import 'package:shiftly/features/payroll/domain/payroll_period_repository.dart';

class ApiPayrollPeriodRepository extends ApiWorkforceBase
    implements PayrollPeriodRepository {
  ApiPayrollPeriodRepository(super.dio);

  @override
  Future<List<PayrollPeriodLock>> listLocks(String workspaceId) =>
      request(() async {
        final res = await dio.get<Object?>(
          '/workspaces/$workspaceId/payroll/periods',
        );
        final body = asJsonMap(res.data);
        return asJsonList(body['data'])
            .map((e) => PayrollPeriodLock.fromJson(asJsonMap(e)))
            .toList(growable: false);
      });

  @override
  Future<PayrollPeriodLock> lockPeriod(
    String workspaceId, {
    required int year,
    required int month,
    String? note,
  }) => request(() async {
    final res = await dio.post<Object?>(
      '/workspaces/$workspaceId/payroll/periods/lock',
      data: {'year': year, 'month': month, 'note': ?note},
    );
    return PayrollPeriodLock.fromJson(asJsonMap(res.data));
  });

  @override
  Future<void> unlockPeriod(
    String workspaceId, {
    required int year,
    required int month,
  }) => request(
    () => dio.post<Object?>(
      '/workspaces/$workspaceId/payroll/periods/unlock',
      data: {'year': year, 'month': month},
    ),
  );
}
