import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/core/session/session_coordinator.dart';
import 'package:shiftly/features/workspaces/domain/entities/workspace_join_link.dart';
import 'package:shiftly/features/workspaces/presentation/cubit/workspaces_cubit.dart';
import 'package:url_launcher/url_launcher.dart';

import 'confirm_join_code_rotation.dart';
import 'workspace_quick_invite_sheet.dart';

abstract class WorkspaceQuickInviteSheetActions
    extends State<WorkspaceQuickInviteSheet> {
  late String code = widget.initialCode;
  bool rotating = false;

  String get joinUrl => buildWorkspaceJoinUrl(code);

  String _shareMessage(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    if (isArabic) {
      return 'انضم إلى فريق "${widget.workspaceName}" على Shiftly:\n'
          '$joinUrl\n\n'
          'أو أدخل كود الانضمام داخل التطبيق: $code';
    }
    return 'Join "${widget.workspaceName}" on Shiftly:\n'
        '$joinUrl\n\n'
        'Or enter workspace code in the app: $code';
  }

  Future<void> copy(String value, String toastMessage) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) ToastService.success(context, message: toastMessage);
  }

  Future<void> shareWhatsApp() async {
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

  Future<void> shareGeneric() async {
    try {
      await SharePlus.instance.share(ShareParams(text: _shareMessage(context)));
    } catch (_) {
      if (mounted) await copy(joinUrl, 'Invite link copied');
    }
  }

  Future<void> rotateCode() async {
    final confirmed = await confirmJoinCodeRotation(context);
    if (confirmed != true || !mounted) return;
    setState(() => rotating = true);
    final nextCode = await context.read<WorkspacesCubit>().rotateCode(
      widget.workspaceId,
    );
    if (!mounted) return;
    setState(() {
      rotating = false;
      if (nextCode != null && nextCode.isNotEmpty) {
        code = nextCode;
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
}
