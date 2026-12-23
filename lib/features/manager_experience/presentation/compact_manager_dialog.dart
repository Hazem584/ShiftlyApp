import 'package:flutter/material.dart';
import 'package:shiftly/core/theme/app_palette.dart';

Widget buildCompactManagerDialog(
  BuildContext context,
  Widget? title,
  Widget? content,
  List<Widget>? actions,
  VoidCallback? onBack,
) {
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
                if (onBack != null) BackButton(onPressed: onBack),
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
                      child: title,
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
