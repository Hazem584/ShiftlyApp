import 'package:shiftly/features/holidays/domain/holiday_models.dart';

abstract interface class HolidaysRepository {
  Future<HolidaysOverviewModel> list(String workspaceId, {int? year});

  Future<HolidayPolicyModel> updatePolicy(
    String workspaceId,
    HolidayPolicyModel policy,
  );

  Future<PublicHolidayModel> create(
    String workspaceId, {
    required String name,
    required String date,
    required bool isPaid,
    required double workPayMultiplier,
  });

  Future<int> importPresets(
    String workspaceId, {
    String? countryCode,
    int? year,
  });

  Future<void> remove(String workspaceId, String holidayId);
}
