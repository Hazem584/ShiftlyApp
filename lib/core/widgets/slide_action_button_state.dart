import 'package:flutter/material.dart';
import 'package:shiftly/core/utils/app_haptics.dart';
import 'package:shiftly/core/widgets/slide_action_button.dart';
import 'package:shiftly/core/widgets/slide_action_thumb.dart';

class SlideActionButtonState extends State<SlideActionButton> {
  double _progress = 0;

  void _confirm() {
    if (widget.busy || widget.onConfirmed == null) return;
    hapticMedium();
    setState(() => _progress = 0);
    widget.onConfirmed!.call();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = widget.accentColor ?? colors.primary;
    final enabled = !widget.busy && widget.onConfirmed != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const h = 54.0, t = 46.0, p = 4.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxDrag = (constraints.maxWidth - t - p * 2).clamp(1.0, 2000.0);
        final offset = _progress * maxDrag;
        return Semantics(
          button: true,
          enabled: enabled,
          label: widget.label,
          child: GestureDetector(
            onTap: enabled ? _confirm : null,
            onHorizontalDragStart: enabled ? (_) => hapticLight() : null,
            onHorizontalDragUpdate: enabled
                ? (d) {
                    final delta = (rtl ? -d.delta.dx : d.delta.dx) / maxDrag;
                    setState(
                      () => _progress = (_progress + delta).clamp(0.0, 1.0),
                    );
                  }
                : null,
            onHorizontalDragEnd: enabled
                ? (_) => _progress >= 0.7
                      ? _confirm()
                      : setState(() => _progress = 0)
                : null,
            child: Container(
              height: h,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: enabled ? 0.14 : 0.08),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: accent.withValues(alpha: enabled ? 0.45 : 0.2),
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PositionedDirectional(
                    start: 0,
                    top: 0,
                    bottom: 0,
                    width: t + p * 2 + offset,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                  ),
                  Text(
                    widget.label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: enabled ? accent : colors.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  PositionedDirectional(
                    start: p + offset,
                    child: SlideActionThumb(
                      size: t,
                      enabled: enabled,
                      busy: widget.busy,
                      accent: accent,
                      icon: widget.icon,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
