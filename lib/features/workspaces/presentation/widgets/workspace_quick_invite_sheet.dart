import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_join_link.dart';
import 'package:shiftly/features/workspaces/presentation/cubit/workspaces_cubit.dart';
import 'package:shiftly/features/workspaces/presentation/widgets/workspace_qr_code.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showWorkspaceQuickInviteSheet(BuildContext context) async {
  final workspace =
      context.read<SessionCoordinator>().state.activeMembership?.workspace;
  if (workspace == null) {
    ToastService.error(context, message: 'No active workspace selected.');
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => WorkspaceQuickInviteSheet(
      workspaceId: workspace.id,
      workspaceName: workspace.name,
      initialCode: workspace.code,
    ),
  );
}

class WorkspaceQuickInviteSheet extends StatefulWidget {
  const WorkspaceQuickInviteSheet({
    required this.workspaceId,
    required this.workspaceName,
    required this.initialCode,
    super.key,
  });

  final String workspaceId;
  final String workspaceName;
  final String initialCode;

  @override
  State<WorkspaceQuickInviteSheet> createState() =>
      _WorkspaceQuickInviteSheetState();
}

class _WorkspaceQuickInviteSheetState extends State<WorkspaceQuickInviteSheet> {
  late String _code = widget.initialCode;
  bool _rotating = false;

  String get _joinUrl => buildWorkspaceJoinUrl(_code);

  String _shareMessage(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    if (isArabic) {
      return 'انضم إلى فريق "${widget.workspaceName}" على Shiftly:\n'
          '$_joinUrl\n\n'
          'أو أدخل كود الانضمام داخل التطبيق: $_code';
    }
    return 'Join "${widget.workspaceName}" on Shiftly:\n'
        '$_joinUrl\n\n'
        'Or enter workspace code in the app: $_code';
  }

  Future<void> _copy(String value, String toastMessage) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) ToastService.success(context, message: toastMessage);
  }

  Future<void> _shareWhatsApp() async {
    final message = _shareMessage(context);
    final waUri = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent(message)}',
    );
    final launched = await launchUrl(
      waUri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      await SharePlus.instance.share(ShareParams(text: message));
    }
  }

  Future<void> _shareGeneric() async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: _shareMessage(context)),
      );
    } catch (_) {
      if (mounted) await _copy(_joinUrl, 'Invite link copied');
    }
  }

  Future<void> _rotateCode() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('Generate new join code?')),
        content: Text(
          context.tr(
            'The previous join link and QR code will stop working immediately.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(context.tr('Generate')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _rotating = true);
    final nextCode = await context.read<WorkspacesCubit>().rotateCode(
      widget.workspaceId,
    );
    if (!mounted) return;
    setState(() {
      _rotating = false;
      if (nextCode != null && nextCode.isNotEmpty) {
        _code = nextCode;
      }
    });
    if (nextCode != null && nextCode.isNotEmpty) {
      context.read<SessionCoordinator>().synchronizeWorkspaceCode(
        widget.workspaceId,
        nextCode,
      );
      ToastService.success(context, message: 'Join code updated.');
    } else {
      ToastService.error(context, message: 'Could not update join code.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr('Quick team invite'),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              context.tr(
                'Share this QR code or WhatsApp link so employees join immediately.',
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 160),
                  opacity: _rotating ? 0.35 : 1.0,
                  child: WorkspaceQrCode(
                    key: ValueKey(_code),
                    data: _joinUrl,
                    size: 196,
                  ),
                ),
                if (_rotating) const CircularProgressIndicator(),
              ],
            ),
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _copy(_code, 'Workspace code copied'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: palette.field,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: palette.borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _code,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.copy_rounded, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('share-whatsapp-invite'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                ),
                onPressed: _shareWhatsApp,
                icon: const Icon(Icons.chat_outlined),
                label: Text(context.tr('Share on WhatsApp')),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _copy(_joinUrl, 'Invite link copied'),
                    icon: const Icon(Icons.link_rounded, size: 18),
                    label: Text(context.tr('Copy link')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _shareGeneric,
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: Text(context.tr('Share')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _rotating ? null : _rotateCode,
              icon: _rotating
                  ? const SizedBox.square(
                      dimension: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded, size: 18),
              label: Text(context.tr('Generate new join code')),
            ),
          ],
        ),
      ),
    );
  }
}
