Map<String, Object?> workMap(Object? value) =>
    Map<String, Object?>.from(value as Map);
String workName(Object? value) =>
    (workMap(workMap(value)['profile'])['fullName'] as String?) ?? '';
DateTime? workDate(Object? value) =>
    value == null ? null : DateTime.parse(value as String).toUtc();

class WorkPage<T> {
  const WorkPage(this.items, this.total, {this.notice});
  final List<T> items;
  final int total;
  final String? notice;
  factory WorkPage.fromJson(
    Object? value,
    T Function(Map<String, Object?>) parse,
  ) {
    final json = workMap(value);
    return WorkPage(
      (json['data'] as List)
          .map((e) => parse(workMap(e)))
          .toList(growable: false),
      json['total'] as int,
    );
  }
}
