import 'package:flutter/material.dart';
import 'package:shiftly/core/widgets/motion_helpers.dart';
import 'package:shiftly/features/onboarding/presentation/widgets/onboarding_illustration.dart';
import 'package:shiftly/features/onboarding/presentation/widgets/onboarding_illustration_backdrop.dart';

class OnboardingIllustrationState extends State<OnboardingIllustration>
    with SingleTickerProviderStateMixin {
  late final _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(OnboardingIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (canRunAmbientAnimation(context)) {
      if (!_ctrl.isAnimating) _ctrl.repeat(reverse: true);
    } else if (_ctrl.isAnimating || _ctrl.value != 0) {
      _ctrl
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = motionDuration(context, 360);
    return ExcludeSemantics(
      child: onboardingIllustrationBackdrop(
        context,
        medallion: TweenAnimationBuilder<double>(
          tween: Tween(begin: duration == Duration.zero ? 1.0 : 0.86, end: 1.0),
          duration: duration,
          curve: Curves.easeOutBack,
          builder: (_, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, child) => Transform.translate(
              offset: Offset(
                0,
                (Curves.easeInOut.transform(_ctrl.value) - 0.5) * 10,
              ),
              child: child,
            ),
            child: onboardingIllustrationMedallion(
              context,
              widget.content.icon,
            ),
          ),
        ),
      ),
    );
  }
}
