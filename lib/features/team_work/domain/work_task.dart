import 'package:shiftly/core/serialization/api_model_parser.dart';

import 'work_feed_models.dart';

class WorkTask {
  WorkTask.fromJson(Map<String, Object?> json)
    : id = ApiModelParser.string(json, 'id'),
      kind = ApiModelParser.string(json, 'kind'),
      name = json['name'] as String? ?? '',
      detail = json['detail'] as String?,
      minutesLate = json['minutesLate'] as int?,
      startsAt = workDate(json['startsAt']),
      endsAt = workDate(json['endsAt']),
      createdAt = DateTime.parse(json['createdAt'] as String);
  final String id, kind, name;
  final String? detail;
  final int? minutesLate;
  final DateTime createdAt;
  final DateTime? startsAt, endsAt;
  bool get needsDecision =>
      ['ATTENDANCE', 'LEAVE', 'CORRECTION'].contains(kind);
}
