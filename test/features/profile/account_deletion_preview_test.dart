import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/profile/domain/entities/account_deletion_preview.dart';

void main() {
  test('AccountDeletionPreview parses preview payload cleanly', () {
    final preview = AccountDeletionPreview.fromJson({
      'confirmation': 'user@example.com',
      'fingerprint': 'abc123',
      'ownedWorkspaces': [
        {'id': 'ws-1', 'name': 'Instock'},
      ],
      'storageObjects': 4,
      'canDelete': true,
    });
    expect(preview.confirmation, 'user@example.com');
    expect(preview.fingerprint, 'abc123');
    expect(preview.ownedWorkspacesCount, 1);
    expect(preview.storageObjects, 4);
    expect(preview.canDelete, isTrue);
  });
}
