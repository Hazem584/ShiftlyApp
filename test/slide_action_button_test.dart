import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/widgets/slide_action_button.dart';
import 'package:shiftly/core/widgets/slide_action_thumb.dart';

void main() {
  final button = find.byType(SlideActionButton);
  final thumb = find.byType(SlideActionThumb);
  var confirmations = 0;

  Widget buildButton({
    bool rtl = false,
    bool busy = false,
    double width = 320,
  }) => MaterialApp(
    theme: rtl ? ThemeData.dark() : ThemeData.light(),
    home: Scaffold(
      body: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: width,
            child: SlideActionButton(
              label: rtl ? 'اسحب لتسجيل الحضور' : 'Slide to check in',
              icon: Icons.login_rounded,
              allowTap: false,
              busy: busy,
              accentColor: const Color(0xFFA9F1D8),
              onConfirmed: () => confirmations++,
            ),
          ),
        ),
      ),
    ),
  );

  setUp(() => confirmations = 0);

  for (final width in [280.0, 720.0, 1200.0]) {
    for (final rtl in [false, true]) {
      testWidgets('full swipe at width $width, RTL $rtl', (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(buildButton(width: width, rtl: rtl));
        final start = tester.getCenter(thumb);
        final sign = rtl ? -1.0 : 1.0;
        final gesture = await tester.startGesture(start);
        await gesture.moveBy(Offset(sign * 30, 0));
        await gesture.moveBy(Offset(sign * width, 0));
        await tester.pumpAndSettle();
        expect(tester.getCenter(thumb).dx, closeTo(width - start.dx, 0.01));
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);
        expect(confirmations, 0);
        await gesture.up();
        await tester.pumpAndSettle();
        expect(confirmations, 1);
        expect(tester.getCenter(thumb), start);
      });
    }
  }

  testWidgets('short and cancelled swipes animate back without confirming', (
    tester,
  ) async {
    await tester.pumpWidget(buildButton());
    await tester.tap(button);
    final start = tester.getCenter(thumb);
    for (final cancel in [false, true]) {
      final gesture = await tester.startGesture(start);
      await gesture.moveBy(const Offset(30, 0));
      await gesture.moveBy(Offset(cancel ? 240 : 90, 0));
      await tester.pump();
      final dragged = tester.getCenter(thumb).dx;
      if (cancel) {
        await gesture.cancel();
      } else {
        await gesture.up();
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(tester.getCenter(thumb).dx, inExclusiveRange(start.dx, dragged));
      await tester.pumpAndSettle();
      expect(tester.getCenter(thumb), start);
      expect(confirmations, 0);
    }
  });

  testWidgets('busy thumb waits at the end and ignores new swipes', (
    tester,
  ) async {
    await tester.pumpWidget(buildButton());
    final start = tester.getCenter(thumb);
    await tester.pumpWidget(buildButton(busy: true));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.getCenter(thumb).dx, greaterThan(start.dx));
    await tester.drag(button, const Offset(300, 0));
    expect(confirmations, 0);
    await tester.pumpWidget(buildButton());
    await tester.pumpAndSettle();
    expect(tester.getCenter(thumb), start);
  });
}
