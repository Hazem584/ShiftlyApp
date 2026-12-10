class DepartmentCapability {
  const DepartmentCapability({
    required this.permissionKey,
    required this.maxScope,
  });

  final String permissionKey;
  final String maxScope;

  Map<String, dynamic> toJson() => {
    'permissionKey': permissionKey,
    'maxScope': maxScope,
  };

  factory DepartmentCapability.fromJson(Map<String, dynamic> json) {
    return DepartmentCapability(
      permissionKey: json['permissionKey'] as String? ?? '',
      maxScope: json['maxScope'] as String? ?? 'DEPARTMENT',
    );
  }
}
