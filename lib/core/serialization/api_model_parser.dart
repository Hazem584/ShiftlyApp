abstract final class ApiModelParser {
  static Map<String, Object?> map(Object? value, [String name = 'object']) {
    if (value is! Map) throw FormatException('Invalid $name');
    return Map<String, Object?>.from(value);
  }

  static Map<String, Object?>? optionalMap(
    Object? value, [
    String name = 'object',
  ]) {
    if (value == null) return null;
    return map(value, name);
  }

  static List<Object?> list(Object? value, [String name = 'list']) {
    if (value is! List) throw FormatException('Invalid $name');
    return value;
  }

  static String string(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! String || value.isEmpty) {
      throw FormatException('Invalid $key');
    }
    return value;
  }

  static String? optionalString(Object? value) =>
      value is String && value.isNotEmpty ? value : null;

  static String dateKey(
    Map<String, Object?> json,
    String key, {
    bool allowTimestamp = false,
  }) {
    final value = string(json, key);
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) {
      final date = allowTimestamp ? DateTime.tryParse(value) : null;
      if (date == null) throw FormatException('Invalid $key');
      return date.toUtc().toIso8601String().split('T').first;
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw FormatException('Invalid $key');
    }
    return value;
  }

  static String? optionalDateKey(Object? value) {
    if (optionalString(value) == null) return null;
    try {
      return dateKey({'date': value}, 'date', allowTimestamp: true);
    } on FormatException {
      return null;
    }
  }

  static int integer(Map<String, Object?> json, String key, {int minimum = 0}) {
    final value = json[key];
    if (value is! int || value < minimum) throw FormatException('Invalid $key');
    return value;
  }

  static int? optionalInteger(Object? value, {int minimum = 0}) {
    if (value == null) return null;
    if (value is! int || value < minimum) {
      throw const FormatException('Invalid integer');
    }
    return value;
  }

  static DateTime date(Map<String, Object?> json, String key) {
    final value = optionalDate(json[key]);
    if (value == null) throw FormatException('Invalid $key');
    return value;
  }

  static DateTime? optionalDate(Object? value) {
    if (value == null) return null;
    final parsed = value is String ? DateTime.tryParse(value) : null;
    if (parsed == null) throw const FormatException('Invalid date');
    return parsed.toUtc();
  }
}

class ApiPagination {
  const ApiPagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPages;

  factory ApiPagination.fromJson(Map<String, Object?> json) => ApiPagination(
    page: ApiModelParser.integer(json, 'page', minimum: 1),
    limit: ApiModelParser.integer(json, 'limit', minimum: 1),
    total: ApiModelParser.integer(json, 'total'),
    totalPages: ApiModelParser.integer(json, 'totalPages'),
  );
}
