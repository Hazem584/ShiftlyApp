final _uuidPattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  caseSensitive: false,
);

bool isValidRouteUuid(String value) => _uuidPattern.hasMatch(value.trim());

String requireSafeRouteId(String value, {String label = 'ID'}) {
  final trimmed = value.trim();
  if (!_uuidPattern.hasMatch(trimmed)) {
    throw FormatException('Invalid $label');
  }
  return Uri.encodeComponent(trimmed);
}

String encodeRouteSegment(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty ||
      trimmed == '.' ||
      trimmed == '..' ||
      trimmed.contains('/') ||
      trimmed.contains(r'\')) {
    throw const FormatException('Invalid route segment');
  }
  return Uri.encodeComponent(trimmed);
}
