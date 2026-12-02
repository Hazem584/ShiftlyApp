String buildWorkspaceJoinUrl(String code) =>
    'https://shiftlyapp-ecru.vercel.app/join?invite=${Uri.encodeQueryComponent(code.trim().toUpperCase())}';

String extractWorkspaceJoinCode(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  final uri = Uri.tryParse(trimmed);
  if (uri != null) {
    final invite = uri.queryParameters['invite'] ?? uri.queryParameters['code'];
    if (invite != null && invite.trim().isNotEmpty) {
      return invite.trim().toUpperCase();
    }
  }
  return trimmed.toUpperCase();
}
