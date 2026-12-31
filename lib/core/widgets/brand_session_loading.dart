import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/theme/app_palette.dart';
import 'package:shiftly/core/widgets/brand_loading_bar.dart';
import 'package:shiftly/core/widgets/brand_logo_halo.dart';
import 'package:shiftly/core/widgets/motion_entry.dart';
import 'package:shiftly/core/widgets/splash_mark.dart';

class BrandSessionLoading extends StatelessWidget {
  const BrandSessionLoading({this.manager, super.key});
  final bool? manager;
  static const tagline = 'Your team. Every shift. In sync.';

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final palette = AppPalette.of(context);
    final accent = manager == true ? palette.info : palette.primaryColor;
    final subtitle = switch (manager) {
      true => 'Your team at a glance',
      false => 'Your shift at a glance',
      null => tagline,
    };
    return Scaffold(
      backgroundColor: dark ? const Color(0xFF101426) : const Color(0xFFF7F8FC),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -.16),
            radius: .8,
            colors: [
              accent.withValues(alpha: .15),
              accent.withValues(alpha: 0),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (manager == null) ...[
                    const BrandLogoHalo(size: 108),
                    const SizedBox(height: 12),
                  ] else
                    SplashMark(manager: manager, accent: accent),
                  if (manager != null)
                    Text(
                      context.tr(
                        manager! ? 'Manager workspace' : 'Employee workspace',
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: palette.ink,
                          ),
                    ),
                  const SizedBox(height: 8),
                  MotionEntry(
                    order: 1,
                    child: Text(
                      context.tr(subtitle),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        color: dark
                            ? const Color(0xFFB2BDD4)
                            : const Color(0xFF52607A),
                        fontSize: 16,
                        height: 1.6,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (manager == null) ...[
                    const SizedBox(height: 22),
                    const MotionEntry(order: 2, child: BrandLoadingBar()),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
