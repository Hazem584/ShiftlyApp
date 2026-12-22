import 'package:dio/dio.dart';

import 'auth_interceptor_exceptions.dart';

const _personal = {
  '/attendance/me',
  '/dashboard/me',
  '/leave-requests/me',
  '/shift-templates/me',
  '/personal-tasks',
};

const _workspace = {
  'dashboard',
  'attendance',
  'attendance/requests',
  'attendance-controls',
  'attendance-schedule',
  'shift-templates',
  'leave-requests',
  'employees',
  'invitations',
  'holidays',
  'holidays/policy',
  'team-work/tasks',
  'team-work/assigned-tasks',
  'team-work/corrections',
  'team-work/announcements',
  'work-locations',
  'payroll/report-totals',
  'dashboard/payroll',
  'payroll/entries',
};

bool canShareRead(RequestOptions request, Uri base) {
  if (request.method != 'GET' ||
      request.responseType != ResponseType.json ||
      request.data != null ||
      request.cancelToken != null ||
      request.onReceiveProgress != null ||
      request.responseDecoder != null ||
      request.extra.isNotEmpty ||
      request.queryParameters.containsKey('clientAttendanceId') ||
      !isAllowedAuthUri(request.uri, base)) {
    return false;
  }
  if (_personal.contains(request.path)) return true;
  final segments = request.path.split('/');
  return segments.length >= 4 &&
      segments.first.isEmpty &&
      segments[1] == 'workspaces' &&
      segments[2].isNotEmpty &&
      _workspace.contains(segments.skip(3).join('/'));
}

Object? copyReadData(Object? value) => switch (value) {
  Map<String, dynamic> map => <String, dynamic>{
    for (final entry in map.entries) entry.key: copyReadData(entry.value),
  },
  List<dynamic> list => <dynamic>[for (final item in list) copyReadData(item)],
  _ => value,
};
