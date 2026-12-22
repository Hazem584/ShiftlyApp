import 'package:shiftly/core/security/clear_stale_totp_enrollment.dart';
import 'package:shiftly/core/security/totp_client.dart';
import 'package:shiftly/core/security/totp_enrollment.dart';
import 'package:shiftly/core/security/totp_factor_info.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

export 'package:shiftly/core/security/totp_factor_info.dart';

class TotpTwoFactorService {
  TotpTwoFactorService({GoTrueClient? Function()? clientProvider})
    : _clientProvider = clientProvider ?? tryTotpClient;
  final GoTrueClient? Function() _clientProvider;
  ({String userId, TotpEnrollment value})? _pending;
  GoTrueClient? get _auth => _clientProvider();

  Future<bool> needsVerification() async {
    final auth = _auth;
    if (auth == null || auth.currentSession == null) return false;
    try {
      final aal = auth.mfa.getAuthenticatorAssuranceLevel();
      return aal.currentLevel == AuthenticatorAssuranceLevels.aal1 &&
          aal.nextLevel == AuthenticatorAssuranceLevels.aal2;
    } catch (_) {
      return true;
    }
  }

  Future<List<TotpFactorInfo>> listVerifiedFactors() async {
    final auth = _auth;
    if (auth == null) return const [];
    final user = (await auth.getUser()).user;
    return (user?.factors ?? const <Factor>[])
        .where(
          (f) =>
              f.factorType == FactorType.totp &&
              f.status == FactorStatus.verified,
        )
        .map(
          (f) => TotpFactorInfo(
            id: f.id,
            label: f.friendlyName ?? 'Authenticator',
          ),
        )
        .toList(growable: false);
  }

  Future<TotpEnrollment> enrollTotp({String? accountLabel}) async {
    final auth = _auth;
    if (auth == null) throw StateError('Authentication service unavailable');
    final user = (await auth.getUser()).user;
    if (user == null || auth.currentUser?.id != user.id) {
      throw StateError('Authentication session changed');
    }
    final factors = user.factors ?? const <Factor>[];
    final pending = _pending;
    if (pending?.userId == user.id &&
        factors.any(
          (f) =>
              f.id == pending!.value.factorId &&
              f.status == FactorStatus.unverified,
        )) {
      return pending!.value;
    }
    _pending = null;
    await clearStaleTotpEnrollment(auth, user, factors);
    final res = await auth.mfa.enroll(
      factorType: FactorType.totp,
      issuer: 'ShiftlyApp',
      friendlyName: 'ShiftlyApp Authenticator',
    );
    if (auth.currentUser?.id != user.id) {
      throw StateError('Authentication session changed');
    }
    final enrollment = buildTotpEnrollment(
      res.id,
      res.totp?.secret,
      res.totp?.uri,
      user.email ?? accountLabel,
    );
    _pending = (userId: user.id, value: enrollment);
    return enrollment;
  }

  Future<void> verifyTotp({
    required String factorId,
    required String code,
  }) async {
    final auth = _auth;
    if (auth == null) throw StateError('Authentication service unavailable');
    await auth.mfa.challengeAndVerify(factorId: factorId, code: code.trim());
    if (_pending?.value.factorId == factorId) _pending = null;
  }

  Future<void> disableTotp(String factorId) async {
    final auth = _auth;
    if (auth == null) throw StateError('Authentication service unavailable');
    await auth.mfa.unenroll(factorId);
  }
}
