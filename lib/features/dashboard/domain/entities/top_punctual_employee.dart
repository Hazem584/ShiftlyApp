import 'package:equatable/equatable.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';

class TopPunctualEmployee extends Equatable {
  const TopPunctualEmployee({
    required this.employeeMembershipId,
    required this.fullName,
    required this.onTimeCount,
    required this.totalCount,
    required this.punctualityRate,
    this.jobTitle,
  });

  final String employeeMembershipId;
  final String fullName;
  final String? jobTitle;
  final int onTimeCount;
  final int totalCount;
  final int punctualityRate;

  static TopPunctualEmployee? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, Object?>.from(raw);
    final id = ApiModelParser.optionalString(json['employeeMembershipId']);
    if (id == null) return null;
    return TopPunctualEmployee(
      employeeMembershipId: id,
      fullName: ApiModelParser.optionalString(json['fullName']) ?? 'Employee',
      jobTitle: ApiModelParser.optionalString(json['jobTitle']),
      onTimeCount: ApiModelParser.optionalInteger(json['onTimeCount']) ?? 0,
      totalCount: ApiModelParser.optionalInteger(json['totalCount']) ?? 0,
      punctualityRate:
          ApiModelParser.optionalInteger(json['punctualityRate']) ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    employeeMembershipId,
    fullName,
    jobTitle,
    onTimeCount,
    totalCount,
    punctualityRate,
  ];
}
