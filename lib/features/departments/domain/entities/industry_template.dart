class IndustryTemplate {
  const IndustryTemplate({
    required this.key,
    required this.name,
    required this.description,
    required this.departmentCount,
  });

  final String key;
  final String name;
  final String description;
  final int departmentCount;

  factory IndustryTemplate.fromJson(Map<String, dynamic> json) {
    return IndustryTemplate(
      key: json['key'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      departmentCount: (json['departmentCount'] as num?)?.toInt() ?? 0,
    );
  }
}
