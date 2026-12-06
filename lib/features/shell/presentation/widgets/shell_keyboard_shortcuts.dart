import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shiftly/features/shell/presentation/widgets/desktop_quick_jump_dialog.dart';

class ShellKeyboardShortcuts extends StatelessWidget {
  const ShellKeyboardShortcuts({
    required this.onSelectBranch,
    required this.child,
    super.key,
  });

  final ValueChanged<int> onSelectBranch;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
            showDesktopQuickJumpDialog(context),
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () =>
            showDesktopQuickJumpDialog(context),
        const SingleActivator(LogicalKeyboardKey.digit1, alt: true): () =>
            onSelectBranch(0),
        const SingleActivator(LogicalKeyboardKey.digit2, alt: true): () =>
            onSelectBranch(1),
        const SingleActivator(LogicalKeyboardKey.digit3, alt: true): () =>
            onSelectBranch(2),
        const SingleActivator(LogicalKeyboardKey.digit4, alt: true): () =>
            onSelectBranch(3),
        const SingleActivator(LogicalKeyboardKey.digit5, alt: true): () =>
            onSelectBranch(4),
      },
      child: Focus(autofocus: false, child: child),
    );
  }
}
