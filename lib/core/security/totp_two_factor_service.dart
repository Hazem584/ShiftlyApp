import 'package:supabase_flutter/supabase_flutter.dart';

class TotpFactorInfo {
  const TotpFactorInfo({required this.id, required this.label});
  final String id;
  final String label;
}

class TotpTwoFactorService {
  GoTrueClient? get _auth {
    try {
      return Supabase.instance.client.auth;
    } catch (_) {
      return null;
    }
  }

  Future<bool> needsVerification() async {
    final auth = _auth;
    if (auth == null) return false;
    try {
      final aal = auth.mfa.getAuthenticatorAssuranceLevel();
      return aal.currentLevel == AuthenticatorAssuranceLevels.aal1 &&
          aal.nextLevel == AuthenticatorAssuranceLevels.aal2;
    } catch (_) {
      return false;
    }
  }

  Future<List<TotpFactorInfo>> listVerifiedFactors() async {
    final auth = _auth;
    if (auth == null) return const [];
    final res = await auth.mfa.listFactors();
    return res.totp
        .where((f) => f.status == FactorStatus.verified)
        .map((f) => TotpFactorInfo(id: f.id, label: f.friendlyName ?? 'Authenticator'))
        .toList(growable: false);
  }

  Future<({String factorId, String secret, String uri})> enrollTotp({String? accountLabel}) async {
    final auth = _auth;
    if (auth == null) throw StateError('Authentication service unavailable');
    final existing = await auth.mfa.listFactors();
    for (final f in existing.totp.where((f) => f.status == FactorStatus.unverified)) {
      await auth.mfa.unenroll(f.id);
    }
    final res = await auth.mfa.enroll(
      factorType: FactorType.totp,
      issuer: 'ShiftlyApp',
      friendlyName: 'ShiftlyApp Authenticator',
    );
    final secret = res.totp?.secret ?? '';
    final label = (accountLabel?.trim().isNotEmpty == true)
        ? accountLabel!.trim()
        : (auth.currentUser?.email ?? 'Account');
    final uri = secret.isNotEmpty
        ? 'otpauth://totp/${Uri.encodeComponent('ShiftlyApp:$label')}?secret=$secret&issuer=ShiftlyApp'
        : (res.totp?.uri ?? '');
    return (factorId: res.id, secret: secret, uri: uri);
  }

  Future<void> verifyTotp({required String factorId, required String code}) async {
    final auth = _auth;
    if (auth == null) throw StateError('Authentication service unavailable');
    await auth.mfa.challengeAndVerify(factorId: factorId, code: code.trim());
  }

  Future<void> disableTotp(String factorId) async {
    final auth = _auth;
    if (auth == null) throw StateError('Authentication service unavailable');
    await auth.mfa.unenroll(factorId);
  }
}
