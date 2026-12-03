import 'package:flutter/material.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/theme/manager_design.dart';
import 'package:shiftly/core/widgets/manager_form_page.dart';

class ManagerDialog extends StatelessWidget {
  const ManagerDialog({
    this.title,
    this.content,
    this.actions,
    this.insetPadding = const EdgeInsets.symmetric(
      horizontal: 40,
      vertical: 24,
    ),
    this.contentPadding = const EdgeInsets.fromLTRB(24, 20, 24, 24),
    this.actionsPadding = EdgeInsets.zero,
    this.scrollable = false,
    this.compact = false,
    this.shape,
    this.onBack,
    super.key,
  });
  final Widget? title, content;
  final List<Widget>? actions;
  final EdgeInsets insetPadding;
  final EdgeInsetsGeometry contentPadding, actionsPadding;
  final bool scrollable;
  final bool compact;
  final ShapeBorder? shape;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    if (compact) return _buildCompactDialog(context);
    return ManagerDesign.applies(context)
        ? ManagerFormPage(
            title: '',
            header: title,
            onBack: onBack,
            content: content ?? const SizedBox.shrink(),
            actions: actions ?? const [],
          )
        : AlertDialog(
            title: title,
            content: content,
            actions: actions,
            insetPadding: insetPadding,
            contentPadding: contentPadding,
            actionsPadding: actionsPadding,
            scrollable: scrollable,
            shape: shape,
          );
  }

  Widget _buildCompactDialog(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final actionList = actions ?? const <Widget>[];
    final maxHeight = MediaQuery.sizeOf(context).height * 0.84;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 420, maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 10, 10),
              child: Row(
                children: [
                  if (onBack != null)
                    BackButton(onPressed: onBack),
                  if (title != null)
                    Expanded(
                      child: DefaultTextStyle(
                        style:
                            theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ) ??
                            const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                        child: title!,
                      ),
                    )
                  else
                    const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.maybePop(context),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: palette.borderColor),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: content ?? const SizedBox.shrink(),
              ),
            ),
            if (actionList.isNotEmpty) ...[
              Divider(height: 1, color: palette.borderColor),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: actionList.length == 2
                    ? Row(
                        children: [
                          Expanded(child: actionList[0]),
                          const SizedBox(width: 10),
                          Expanded(child: actionList[1]),
                        ],
                      )
                    : Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 10,
                        runSpacing: 8,
                        children: actionList,
                      ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
