import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/communication/presentation/delete_my_account_dialog.dart';
import 'package:shiftly/features/profile/domain/repositories/self_account_deletion_repository.dart';

class DeleteMyAccountTile extends StatefulWidget {
  const DeleteMyAccountTile({super.key});

  @override
  State<DeleteMyAccountTile> createState() => _DeleteMyAccountTileState();
}

class _DeleteMyAccountTileState extends State<DeleteMyAccountTile> {
  bool _busy = false;

  Future<void> _startDeletion() async {
    if (_busy || !getIt.isRegistered<SelfAccountDeletionRepository>()) return;
    final repo = getIt<SelfAccountDeletionRepository>();
    setState(() => _busy = true);
    try {
      final preview = await repo.preview();
      if (!mounted) return;
      final confirmed = await showDeleteMyAccountDialog(
        context,
        preview: preview,
        onConfirm: (c) => repo.deleteAccount(
          confirmation: c,
          fingerprint: preview.fingerprint,
        ),
      );
      if (confirmed && mounted) {
        ToastService.success(context, message: context.tr('Account deletion started'));
        await context.read<SessionCoordinator?>()?.signOut();
      }
    } catch (e) {
      if (mounted) ToastService.error(context, message: ApiErrorParser.parse(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!getIt.isRegistered<SelfAccountDeletionRepository>()) {
      return const SizedBox.shrink();
    }
    final err = Theme.of(context).colorScheme.error;
    return Card(
      color: err.withValues(alpha: 0.06),
      child: ListTile(
        key: const Key('delete-my-account'),
        leading: Icon(Icons.delete_forever_outlined, color: err),
        title: Text(context.tr('Delete my account'), style: TextStyle(color: err, fontWeight: FontWeight.w600)),
        subtitle: Text(context.tr('Permanently delete your account and data')),
        trailing: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : null,
        onTap: _busy ? null : _startDeletion,
      ),
    );
  }
}
