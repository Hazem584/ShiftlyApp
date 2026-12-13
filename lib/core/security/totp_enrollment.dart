typedef TotpEnrollment = ({String factorId, String secret, String uri});

TotpEnrollment buildTotpEnrollment(
  String id,
  String? secret,
  String? uri,
  String? email,
) {
  final supplied = Uri.tryParse(uri ?? '');
  final key =
      (secret?.isNotEmpty == true
              ? secret
              : supplied?.queryParameters['secret'])
          ?.trim();
  if (key == null ||
      !RegExp(r'^[A-Z2-7]+=*$', caseSensitive: false).hasMatch(key)) {
    throw const FormatException('Invalid authenticator enrollment');
  }
  const issuer = 'Shiftly';
  final account = email?.trim();
  final path = Uri.encodeComponent(
    account?.isNotEmpty == true ? account! : 'Account',
  );
  final query = Uri(
    queryParameters: {
      if (supplied != null) ...supplied.queryParameters,
      'secret': key,
      'issuer': issuer,
    },
  ).query;
  return (
    factorId: id,
    secret: key,
    uri: 'otpauth://totp/$issuer:$path?$query',
  );
}
