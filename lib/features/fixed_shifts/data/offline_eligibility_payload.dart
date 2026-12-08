import 'package:shiftly/core/serialization/api_model_parser.dart';

Map<String, Object?> refreshOfflineEligibility(Object? data, DateTime now) {
  final saved = ApiModelParser.map(data);
  final lastVerified = ApiModelParser.date(saved, 'evaluatedAt');
  final canUse =
      !now.isBefore(lastVerified) &&
      now.difference(lastVerified) <= const Duration(hours: 72) &&
      saved['openAttendance'] == null &&
      const {'ASSIGNED', 'SHIFT_ASSIGNMENT_REQUIRED'}.contains(saved['status']);
  final savedOccurrences = ApiModelParser.list(
    saved['authorizedOccurrences'] ?? [],
  );
  final occurrences = [
    for (final value in savedOccurrences)
      _refreshOccurrence(ApiModelParser.map(value), now, canUse),
  ];
  final eligible =
      occurrences.where((item) => item['eligible'] == true).toList()..sort(
        (a, b) => ApiModelParser.date(
          b,
          'scheduledStartAt',
        ).compareTo(ApiModelParser.date(a, 'scheduledStartAt')),
      );
  final recommended =
      eligible
          .where(
            (item) =>
                !ApiModelParser.date(item, 'scheduledStartAt').isAfter(now),
          )
          .firstOrNull ??
      eligible.lastOrNull;
  if (recommended != null) recommended['recommended'] = true;
  return {
    ...saved,
    'authorizedOccurrences': occurrences,
    'eligibleTemplates': eligible,
    'recommended': recommended,
  };
}

Map<String, Object?> _refreshOccurrence(
  Map<String, Object?> occurrence,
  DateTime now,
  bool canUse,
) {
  final start = ApiModelParser.date(occurrence, 'scheduledStartAt');
  final windowStart = ApiModelParser.date(occurrence, 'checkInWindowStart');
  final windowEnd = ApiModelParser.date(occurrence, 'checkInWindowEnd');
  final grace =
      ApiModelParser.optionalInteger(
        ApiModelParser.map(occurrence['template'])['graceMinutes'],
      ) ??
      0;
  final eligible =
      canUse &&
      occurrence['alreadyUsed'] == false &&
      occurrence['pendingReview'] != true &&
      !now.isBefore(windowStart) &&
      !now.isAfter(windowEnd);
  final delay = now.difference(start);
  final late = now.isAfter(start.add(Duration(minutes: grace)));
  return {
    ...occurrence,
    'eligible': eligible,
    'recommended': false,
    'expectedClockInClassification': now.isBefore(start)
        ? 'EARLY'
        : late
        ? 'LATE'
        : 'ON_TIME',
    'lateMinutes': late ? delay.inMinutes : 0,
  };
}
