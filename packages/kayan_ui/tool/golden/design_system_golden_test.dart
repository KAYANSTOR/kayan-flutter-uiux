import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kayan_ui/kayan_ui.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('design system $brightness $direction', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 720);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(MaterialApp(
          theme: kayanTheme(brightness: brightness),
          home: Scaffold(body: Directionality(textDirection: direction,
            child: RepaintBoundary(key: const ValueKey('golden'), child:
              Padding(padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const KayanCard(child: Text('KAYAN / UI')),
                    KayanButton(label: 'Save', onPressed: () {}),
                    const KayanField(label: 'Name'),
                    const KayanStatePanel(title: 'Ready', icon: Icons.check_circle),
                  ],
                ),
              ),
            ),
          )),
        ));
        await tester.pumpAndSettle();
        await expectLater(find.byKey(const ValueKey('golden')),
          matchesGoldenFile('baselines/${brightness.name}_${direction.name}.png'));
      });
    }
  }
}
