String buildWorkspaceJoinUrl(String code) =>
    'https://shiftly-app-smoky.vercel.app/join?code=${Uri.encodeQueryComponent(code.trim().toUpperCase())}';

String extractWorkspaceJoinCode(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  final uri = Uri.tryParse(trimmed);
  if (uri != null && uri.queryParameters.containsKey('code')) {
    return (uri.queryParameters['code'] ?? '').trim().toUpperCase();
  }
  return trimmed.toUpperCase();
}
