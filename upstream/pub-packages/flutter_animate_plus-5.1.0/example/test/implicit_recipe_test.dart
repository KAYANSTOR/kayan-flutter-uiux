import 'package:example/recipes/implicit_demo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in [const Size(320, 640), const Size(390, 844)]) {
    testWidgets('implicit controls work and footer scrolls at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: ImplicitDemoPage()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tile 2'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Dim tiles'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final fades = tester.widgetList<FadeTransition>(
        find.byType(FadeTransition),
      );
      expect(
        fades.any((fade) => fade.opacity.value > .35 && fade.opacity.value < 1),
        isTrue,
      );
      await tester.tap(find.text('Lift tiles'));
      await tester.pumpAndSettle();
      expect(
        tester.widgetList<Switch>(find.byType(Switch)).every((s) => s.value),
        isTrue,
      );
      await tester.scrollUntilVisible(
        find.text('Independent destinations'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.text('Independent destinations')),
        alignment: .2,
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Independent destinations').hitTestable(),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('reduced motion updates immediately and exposes its status', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: child!,
        ),
        home: const ImplicitDemoPage(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dim tiles'));
    await tester.pump();
    final fades = tester
        .widgetList<FadeTransition>(find.byType(FadeTransition))
        .where((fade) => fade.opacity.value != 1);
    expect(fades.length, 3);
    expect(fades.every((fade) => fade.opacity.value == .35), isTrue);
    expect(
      find.text('Reduced motion: changes apply immediately.'),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
  });
}
