import 'package:flutter/material.dart';
import 'package:shiftly/core/localization/app_localizations.dart';

import 'scenes/launch_art.dart';
import 'scenes/scene_caption.dart';
import 'scenes/scene_view.dart';

class BrandSessionLoading extends StatelessWidget {
  const BrandSessionLoading({this.manager, super.key});
  final bool? manager;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scene = LaunchArt.scene;
    final admin = manager ?? LaunchArt.role;
    final accent = admin == true
        ? const Color(0xff9683ff)
        : const Color(0xff24c6af);
    final background = dark ? const Color(0xff101426) : const Color(0xfff7f8fc);
    if (scene == null) return Scaffold(backgroundColor: background);
    if (!LaunchArt.elapsed.isRunning) {
      LaunchArt.elapsed.start();
    }
    return Scaffold(
      backgroundColor: background,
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
                    SceneView(scene, DateTime.now().hour),
                    const SizedBox(height: 16),
                    Text(
                      context.tr(sceneCaption(scene)),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 21,
                        color: dark
                            ? const Color(0xffedf6f8)
                            : const Color(0xff182344),
                      ),
                    ),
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
