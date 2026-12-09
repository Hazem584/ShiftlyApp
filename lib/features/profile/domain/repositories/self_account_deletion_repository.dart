import 'package:shiftly/features/profile/domain/entities/account_deletion_preview.dart';

abstract interface class SelfAccountDeletionRepository {
  Future<AccountDeletionPreview> preview();

  Future<void> deleteAccount({
    required String confirmation,
    required String fingerprint,
  });
}
