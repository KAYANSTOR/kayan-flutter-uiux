import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kayan_ui/kayan_ui.dart';

void main() {
  for (final width in [320.0, 480.0, 1024.0]) {
    for (final direction in TextDirection.values) {
      for (final brightness in Brightness.values) {
        testWidgets('responsive controls $width $direction $brightness',
            (tester) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 900);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          var taps = 0;
          await tester.pumpWidget(MaterialApp(
            theme: kayanTheme(brightness: brightness),
            home: Scaffold(body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: Directionality(textDirection: direction,
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  KayanButton(label: 'حفظ / Save', onPressed: () => taps++),
                  const KayanField(label: 'الاسم / Name'),
                  const KayanAdaptiveGrid(children: [
                    KayanCard(child: Text('عنصر / Item')),
                    KayanCard(child: Text('عنصر / Item')),
                  ]),
                ]),
              ),
            )),
          ));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          final button = find.byType(FilledButton);
          expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
          await tester.tap(button);
          expect(taps, 1);
        });
      }
    }
  }

  testWidgets('primary control satisfies touch target and label guidelines',
      (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(MaterialApp(
      theme: kayanTheme(brightness: Brightness.light),
      home: Scaffold(body: Center(
        child: KayanButton(label: 'حفظ', onPressed: () {}),
      )),
    ));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      semantics.dispose();
    }
  });
}
