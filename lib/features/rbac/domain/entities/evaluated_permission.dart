class EvaluatedPermission {
  const EvaluatedPermission({
    required this.scope,
    required this.departmentIds,
  });

  final String scope;
  final List<String> departmentIds;

  factory EvaluatedPermission.fromJson(Map<String, dynamic> json) {
    final rawIds = json['departmentIds'] as List<Object?>? ?? const [];
    return EvaluatedPermission(
      scope: json['scope'] as String? ?? 'SELF',
      departmentIds: rawIds.whereType<String>().toList(),
    );
  }
}
