abstract class PasswordRecoveryService {
  Future<void> sendResetEmail({required String email});

  Future<void> completeRecovery({
    required Uri recoveryUri,
    required String newPassword,
  });

  Future<void> clearPendingRecoverySession();

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
