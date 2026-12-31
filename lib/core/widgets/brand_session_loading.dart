import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'scenes/launch_art.dart';
import 'scenes/scene_view.dart';

class BrandSessionLoading extends StatelessWidget {
  const BrandSessionLoading({this.manager, super.key});
  final bool? manager;
  static const tagline = 'Shiftly';
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scene = LaunchArt.scene;
    final admin = manager ?? LaunchArt.role;
    final accent = admin == true
        ? const Color(0xff9683ff)
        : const Color(0xff24c6af);
    if (scene != null && !LaunchArt.elapsed.isRunning) {
      LaunchArt.elapsed.start();
    }
    return Scaffold(
      backgroundColor: dark ? const Color(0xff101426) : const Color(0xfff7f8fc),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              accent.withValues(alpha: .19),
              accent.withValues(alpha: 0),
            ],
            radius: .84,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (scene != null) SceneView(scene, DateTime.now().hour),
                    const SizedBox(height: 16),
                    Text(
                      tagline,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 29,
                        letterSpacing: -.7,
                        color: dark
                            ? const Color(0xffedf6f8)
                            : const Color(0xff182344),
                      ),
                    ),
                    if (admin != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        context.tr(
                          admin
                              ? 'Your team at a glance'
                              : 'Your shift at a glance',
                        ),
                        style: TextStyle(
                          color: dark
                              ? const Color(0xffb2bdd4)
                              : const Color(0xff52607a),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
