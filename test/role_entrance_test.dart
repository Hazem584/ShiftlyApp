import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/core/localization/arabic_translations.dart';
import 'package:shiftly/core/session/session_state.dart';
import 'package:shiftly/core/widgets/brand_session_loading.dart';
import 'package:shiftly/core/widgets/role_entrance.dart';

import 'package:shiftly/core/widgets/scenes/activity.dart';
import 'package:shiftly/core/widgets/scenes/launch_art.dart';
import 'package:shiftly/core/widgets/scenes/scene_caption.dart';
import 'package:shiftly/core/widgets/scenes/scene_view.dart';

Widget app(SessionStatus status, {bool still = false, bool ar = false}) =>
    MaterialApp(
      locale: Locale(ar ? 'ar' : 'en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ar ? ThemeData.dark() : ThemeData.light(),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: still,
            textScaler: TextScaler.linear(1.6),
          ),
          child: RoleEntrance(
            status: status,
            child: const Scaffold(body: Text('home')),
          ),
        ),
      ),
    );

void main() {
  setUp(() {
    LaunchArt.finished = false;
    LaunchArt.clear();
    LaunchArt.elapsed.stop();
    LaunchArt.elapsed.reset();
  });
  const manager = SessionStatus.authenticatedManager;
  const employee = SessionStatus.authenticatedEmployee;
  final splash = find.byType(BrandSessionLoading);
  for (final width in [320.0, 768.0, 1440.0]) {
    testWidgets('role entrance at $width', (tester) async {
      await tester.binding.setSurfaceSize(
        Size(width, width == 320 ? 480 : 800),
      );
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(app(SessionStatus.initializing, ar: true));
      expect(splash, findsNothing);
      await tester.pumpWidget(app(employee, ar: true));
      await tester.pump(const Duration(milliseconds: 400));
      final shown = tester.widget<SceneView>(find.byType(SceneView)).activity;
      expect(
        find.text(arabicTranslations[sceneCaption(shown)]!),
        findsOneWidget,
      );
      expect(Directionality.of(tester.element(splash)), TextDirection.rtl);
      expect(find.text('home'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(splash, findsOneWidget);
      await tester.pumpAndSettle();
      expect(splash, findsNothing);
      await tester.pumpWidget(app(SessionStatus.loadingCurrentUser));
      await tester.pumpWidget(app(employee));
      expect(splash, findsNothing);
      await tester.pumpWidget(app(manager));
      await tester.pump(const Duration(milliseconds: 300));

      expect(splash, findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
  for (final ar in [true, false]) {
    testWidgets('each launch scene has one localized caption ar=$ar', (
      tester,
    ) async {
      final seen = <String>{};
      for (final scene in Activity.values.take(12)) {
        LaunchArt.role = scene.index >= 6;
        LaunchArt.scene = scene;
        LaunchArt.finished = false;
        await tester.pumpWidget(
          app(LaunchArt.role! ? manager : employee, ar: ar),
        );
        expect(
          tester.widget<SceneView>(find.byType(SceneView)).activity,
          scene,
        );
        final text = find.descendant(of: splash, matching: find.byType(Text));
        final caption = tester.widget<Text>(text).data!;
        expect(caption, isNot('Shiftly'));
        expect(RegExp(r'[ء-ي]').hasMatch(caption), ar);
        expect(seen.add(caption), isTrue);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
  testWidgets('manager cold start uses team scene', (tester) async {
    await tester.pumpWidget(app(manager));
    expect(find.text(sceneCaption(LaunchArt.scene!)), findsOneWidget);
    expect(find.text('Shiftly'), findsNothing);
    await tester.tap(splash);
    await tester.pump();
    expect(splash, findsNothing);
  });
  testWidgets('reduced motion, sign-out and failed sessions', (tester) async {
    await tester.pumpWidget(app(manager, still: true));
    expect(splash, findsNothing);
    await tester.pumpWidget(app(SessionStatus.unauthenticated));
    await tester.pumpWidget(app(manager));
    expect(splash, findsNothing);
    await tester.pumpWidget(app(SessionStatus.failure));
    expect(splash, findsNothing);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
