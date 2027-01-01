typedef Data = Map<String, dynamic>;
List<Data> rows(Object? value) => (value as List? ?? []).cast<Data>();
bool canManage(Data access) {
  if (access['owner'] == true) return true;
  return rows(access['grants']).any(
    (g) =>
        g['scope'] != 'SELF' &&
        (g['role']['permissions'] as List).any(
          (p) => const {
            'attendance.read',
            'attendance.punch',
            'attendance.review',
            'overtime.review',
            'corrections.review',
            'leave.review',
            'shifts.assign',
            'tasks.assign',
            'payroll.read',
          }.contains(p),
        ),
  );
}

bool has(Data person, String key) => (person['rights'] as List).contains(key);
String? punchPath(Data p) {
  if (!has(p, 'attendance.punch')) return null;
  if (p['openId'] != null) return "clock-out/${p['openId']}";
  if (['break', 'present', 'leave', 'finished'].contains(p['state'])) {
    return null;
  }
  return 'clock-in';
}

class TeamData {
  TeamData(this.json)
    : people = rows(json['items']),
      units = rows(json['units']),
      templates = rows(json['templates']) {
    if (json['page'] is! int ||
        json['total'] is! int ||
        json['timezone'] is! String ||
        people.any((p) => p['id'] is! String || p['rights'] is! List)) {
      throw const FormatException('Invalid team response');
    }
  }
  final Data json;
  final List<Data> people, units, templates;
  String get zone => json['timezone'];
  int get page => json['page'];
  bool get more => page * json['limit'] < json['total'];
  List<Data> get tracked => people.where((p) => p['today'] != null).toList();
  List<(Data, Data)> get requests => [
    for (final p in people)
      for (final r in rows(p['requests'])) (p, r),
  ];
  int minutes(String period, String key) =>
      tracked.fold(0, (v, p) => v + (p[period][key] as int));
}
