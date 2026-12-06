import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';
import 'package:shiftly/features/holidays/domain/holidays_repository.dart';

class HolidaysApiRepository extends ApiWorkforceBase
    implements HolidaysRepository {
  HolidaysApiRepository(super.dio);

  @override
  Future<HolidaysOverviewModel> list(String workspaceId, {int? year}) =>
      request(() async {
        final res = await dio.get<Object?>(
          '/workspaces/$workspaceId/holidays',
          queryParameters: year == null ? null : {'year': year},
        );
        return HolidaysOverviewModel.fromJson(asJsonMap(res.data));
      });

  @override
  Future<HolidayPolicyModel> updatePolicy(
    String workspaceId,
    HolidayPolicyModel policy,
  ) => request(() async {
    final res = await dio.patch<Object?>(
      '/workspaces/$workspaceId/holidays/policy',
      data: {
        'countryCode': policy.countryCode,
        'holidayDefaultPaid': policy.holidayDefaultPaid,
        'holidayWorkMultiplier': policy.holidayWorkMultiplier,
      },
    );
    return HolidayPolicyModel.fromJson(asJsonMap(res.data));
  });

  @override
  Future<PublicHolidayModel> create(
    String workspaceId, {
    required String name,
    required String date,
    required bool isPaid,
    required double workPayMultiplier,
  }) => request(() async {
    final res = await dio.post<Object?>(
      '/workspaces/$workspaceId/holidays',
      data: {
        'name': name.trim(),
        'date': date,
        'isPaid': isPaid,
        'workPayMultiplier': workPayMultiplier,
      },
    );
    return PublicHolidayModel.fromJson(asJsonMap(res.data));
  });

  @override
  Future<int> importPresets(
    String workspaceId, {
    String? countryCode,
    int? year,
  }) => request(() async {
    final res = await dio.post<Object?>(
      '/workspaces/$workspaceId/holidays/import',
      data: {'countryCode': ?countryCode, 'year': ?year},
    );
    final map = asJsonMap(res.data);
    return (map['importedCount'] as num?)?.toInt() ?? 0;
  });

  @override
  Future<void> remove(String workspaceId, String holidayId) => request(
    () => dio.delete<Object?>('/workspaces/$workspaceId/holidays/$holidayId'),
  );
}
