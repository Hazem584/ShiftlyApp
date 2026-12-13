import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> clearStaleTotpEnrollment(
  GoTrueClient auth,
  User user,
  List<Factor> factors,
) async {
  for (final f in factors.where(
    (f) =>
        f.factorType == FactorType.totp &&
        f.status == FactorStatus.unverified &&
        f.friendlyName == 'ShiftlyApp Authenticator',
  )) {
    if (auth.currentUser?.id != user.id) {
      throw StateError('Authentication session changed');
    }
    await auth.mfa.unenroll(f.id);
  }
  if (auth.currentUser?.id != user.id) {
    throw StateError('Authentication session changed');
  }
}
