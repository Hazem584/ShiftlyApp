import 'package:flutter/material.dart';

// Coalesce bursts. The OS notification retains the content and tap action.
final _visible = Expando<bool>();

void showForegroundNoticeCue(OverlayState? overlay) {
  if (overlay == null ||
      !overlay.mounted ||
      _visible[overlay] == true ||
      WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
      MediaQuery.disableAnimationsOf(overlay.context)) {
    return;
  }
  _visible[overlay] = true;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) {
      final colors = Theme.of(context).colorScheme;
      return PositionedDirectional(
        end: 16,
        top: MediaQuery.paddingOf(context).top + 12,
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1100),
              onEnd: () {
                _visible[overlay] = null;
                entry.remove();
                entry.dispose();
              },
              builder: (_, t, child) => Opacity(
                opacity:
                    const Interval(0, .15).transform(t) *
                    (1 - const Interval(.72, 1).transform(t)),
                child: Transform.translate(
                  offset: Offset(
                    0,
                    -12 *
                        (1 -
                            const Interval(
                              0,
                              .3,
                              curve: Curves.easeOut,
                            ).transform(t)),
                  ),
                  child: child,
                ),
              ),
              child: Material(
                type: MaterialType.circle,
                color: colors.primaryContainer,
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Icon(
                    Icons.notifications_active_outlined,
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
  overlay.insert(entry);
}
