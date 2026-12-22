import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadDesignTestFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final name in ['InterTight', 'Cairo']) {
    await (FontLoader(
      name,
    )..addFont(rootBundle.load('assets/fonts/$name-Variable.ttf'))).load();
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  // Allow the engine's async fontsChange system message to settle before any
  // widget tree attaches RelayoutWhenSystemFontsChangeMixin listeners.
  await Future<void>.delayed(Duration.zero);
}
