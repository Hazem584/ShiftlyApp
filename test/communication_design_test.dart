import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shiftly/app.dart';
import 'package:shiftly/core/localization/language_cubit.dart';
import 'package:shiftly/core/localization/language_settings.dart';
import 'package:shiftly/core/localization/memory_language_store.dart';
import 'package:shiftly/core/theme/theme_cubit.dart';
import 'package:shiftly/features/device_sessions/presentation/device_sessions_screen.dart';
import 'package:shiftly/features/profile/data/mock_profile_repository.dart';
import 'package:shiftly/features/settings/presentation/communication_actions.dart';
import 'package:shiftly/features/settings/presentation/notification_unavailable_screen.dart';
import 'package:shiftly/features/settings/presentation/preference_editor_screen.dart';

import 'support/communication_repositories.dart';

Future<void> _capture(WidgetTester tester, String name) async {
  expect(tester.takeException(), isNull);
  if (!const bool.fromEnvironment('COMMUNICATION_PREVIEWS')) return;
  await tester.pump(const Duration(milliseconds: 350));
  await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('communication-capture')),
        )
        .toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('.artifacts/communication-design/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  for (final locale in ['en', 'ar']) {
    for (final dark in [false, true]) {
      testWidgets('communication and settings routes $locale dark=$dark', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        for (final name in ['InterTight', 'Cairo']) {
          await (FontLoader(name)
                ..addFont(rootBundle.load('assets/fonts/$name-Variable.ttf')))
              .load();
        }
        await (FontLoader(
          'MaterialIcons',
        )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
        await tester.pumpWidget(
          RepaintBoundary(
            key: const Key('communication-capture'),
            child: ShiftlyApp.preview(
              languageStore: MemoryLanguageStore(locale),
              profileRepository: MockProfileRepository(delay: Duration.zero),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final context = tester.element(
          find.byKey(const Key('manager-bottom-navigation')),
        );
        final router = GoRouter.of(context);
        await context.read<ThemeCubit>().select(
          dark ? ThemeMode.dark : ThemeMode.light,
        );
        router.go('/profile');
        await tester.pumpAndSettle();
        final suffix = '$locale-${dark ? 'dark' : 'light'}';
        await _capture(tester, 'profile-$suffix');
        await tester.tap(find.byKey(const Key('edit-profile')));
        await tester.pumpAndSettle();
        await _capture(tester, 'personal-information-$suffix');
        await tester.tap(find.byKey(const Key('change-photo')));
        await tester.pumpAndSettle();
        await _capture(tester, 'photo-options-$suffix');
        await _back(tester);
        await tester.pumpAndSettle();
        await _back(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('profile-preferences')));
        await tester.pumpAndSettle();
        await _capture(tester, 'preferences-$suffix');
        for (final key in ['language-selector', 'theme-selector']) {
          await tester.tap(find.byKey(Key(key)));
          await tester.pumpAndSettle();
          await _capture(tester, '$key-$suffix');
          await _back(tester);
          await tester.pumpAndSettle();
        }
        await _back(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('profile-devices-storage')));
        await tester.pumpAndSettle();
        await _capture(tester, 'devices-storage-$suffix');
        await tester.tap(find.byKey(const Key('chat-cache-settings')));
        await tester.pumpAndSettle();
        await _capture(tester, 'cache-$suffix');
        await tester.tap(find.byKey(const Key('clear-chat-cache')));
        await tester.pumpAndSettle();
        await _capture(tester, 'cache-confirmation-$suffix');
        await _back(tester);
        await tester.pumpAndSettle();
        await _back(tester);
        await tester.pumpAndSettle();
        await _back(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('profile-support-service')));
        await tester.pumpAndSettle();
        await _capture(tester, 'service-$suffix');
        await _back(tester);
        await tester.pumpAndSettle();
        void open(Widget page) {
          openCommunicationPage(context, page);
        }

        for (final page in <(String, Widget)>[
          ('unavailable', const NotificationUnavailableScreen()),
        ]) {
          open(page.$2);
          await tester.pumpAndSettle();
          await _capture(tester, '${page.$1}-$suffix');
          await _back(tester);
          await tester.pumpAndSettle();
        }
        open(
          DeviceSessionsScreen(
            repository: CommunicationDevices(),
            onCurrentSessionRevoked: () async {},
          ),
        );
        await tester.pumpAndSettle();
        await _capture(tester, 'device-sessions-$suffix');
        await tester.tap(find.byKey(const Key('logout-all-devices')));
        await tester.pumpAndSettle();
        await _capture(tester, 'revoke-sessions-$suffix');
        await _back(tester);
        await _back(tester);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
  testWidgets('preference choices wait for explicit apply', (tester) async {
    await tester.pumpWidget(
      ShiftlyApp.preview(languageStore: MemoryLanguageStore('en')),
    );
    await tester.pumpAndSettle();
    final context = tester.element(
      find.byKey(const Key('manager-bottom-navigation')),
    );
    final language = context.read<LanguageCubit>();
    final theme = context.read<ThemeCubit>();
    openCommunicationPage(
      context,
      const PreferenceEditorScreen(language: true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-arabic')));
    await tester.pumpAndSettle();
    expect(language.state.language, AppLanguage.english);
    await tester.tap(find.byKey(const Key('apply-language')));
    await tester.pumpAndSettle();
    expect(language.state.language, AppLanguage.arabic);
    await theme.select(ThemeMode.dark);
    openCommunicationPage(context, const PreferenceEditorScreen());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('appearance-light')));
    await tester.pumpAndSettle();
    expect(theme.state.mode, ThemeMode.dark);
    await tester.tap(find.byKey(const Key('apply-appearance')));
    await tester.pumpAndSettle();
    expect(theme.state.mode, ThemeMode.light);
    await tester.pumpWidget(const SizedBox());
  });
}
