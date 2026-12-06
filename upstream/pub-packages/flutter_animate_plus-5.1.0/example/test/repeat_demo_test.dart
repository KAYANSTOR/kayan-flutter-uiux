import 'package:example/recipes/repeat_demo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pause holds the tile and restart begins a new sequence', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RepeatDemoPage()));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('800 ms moving · 1 s resting'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Pause'));
    await tester.pump();
    final held = tester.getCenter(find.byKey(const ValueKey('repeat-tile')));
    await tester.pump(const Duration(seconds: 3));
    expect(tester.getCenter(find.byKey(const ValueKey('repeat-tile'))), held);
    expect(find.text('Paused. Restart begins a new sequence.'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Restart'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 801));
    expect(find.text('800 ms moving · 1 s resting'), findsOneWidget);
    final endpoint = tester.getCenter(
      find.byKey(const ValueKey('repeat-tile')),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester.getCenter(find.byKey(const ValueKey('repeat-tile'))),
      endpoint,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'reduced motion stays still and disables playback at narrow width',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: RepeatDemoPage(),
          ),
        ),
      );
      final held = tester.getCenter(find.byKey(const ValueKey('repeat-tile')));
      await tester.pump(const Duration(seconds: 5));
      expect(tester.getCenter(find.byKey(const ValueKey('repeat-tile'))), held);
      expect(find.text('Reduced motion: a still preview.'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
