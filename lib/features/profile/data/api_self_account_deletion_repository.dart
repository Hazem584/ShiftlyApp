import 'package:shiftly/features/employees/data/api_workforce_base.dart';
import 'package:shiftly/features/employees/data/workforce_json_parser.dart';
import 'package:shiftly/features/profile/domain/entities/account_deletion_preview.dart';
import 'package:shiftly/features/profile/domain/repositories/self_account_deletion_repository.dart';

class ApiSelfAccountDeletionRepository extends ApiWorkforceBase
    implements SelfAccountDeletionRepository {
  ApiSelfAccountDeletionRepository(super.dio);

  @override
  Future<AccountDeletionPreview> preview() => request(() async {
    final res = await dio.get<Object?>('/account/deletion-preview');
    return AccountDeletionPreview.fromJson(asJsonMap(res.data));
  });

  @override
  Future<void> deleteAccount({
    required String confirmation,
    required String fingerprint,
  }) => request(
    () => dio.delete<Object?>(
      '/account',
      data: {'confirmation': confirmation, 'fingerprint': fingerprint},
    ),
  );
}
