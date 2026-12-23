import 'holiday_policy_model.dart';
import 'public_holiday_model.dart';
export 'holiday_policy_model.dart';
export 'public_holiday_model.dart';

const List<(String, String)> kSupportedHolidayCountries = [
  ('EG', 'Egypt'),
  ('SA', 'Saudi Arabia'),
  ('AE', 'United Arab Emirates'),
  ('KW', 'Kuwait'),
  ('QA', 'Qatar'),
  ('BH', 'Bahrain'),
  ('OM', 'Oman'),
];

class HolidaysOverviewModel {
  const HolidaysOverviewModel({required this.policy, required this.holidays});
  final HolidayPolicyModel policy;
  final List<PublicHolidayModel> holidays;

  factory HolidaysOverviewModel.fromJson(Map<String, Object?> json) {
    final policyRaw = json['policy'];
    final listRaw = json['holidays'];
    return HolidaysOverviewModel(
      policy: policyRaw is Map
          ? HolidayPolicyModel.fromJson(Map<String, Object?>.from(policyRaw))
          : const HolidayPolicyModel(
              countryCode: 'EG',
              holidayDefaultPaid: true,
              holidayWorkMultiplier: 2.0,
            ),
      holidays: listRaw is List
          ? listRaw
                .whereType<Map>()
                .map(
                  (m) =>
                      PublicHolidayModel.fromJson(Map<String, Object?>.from(m)),
                )
                .toList(growable: false)
          : const [],
    );
  }
}
