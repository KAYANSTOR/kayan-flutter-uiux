import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_effects/kayan_effects.dart';

void main() {
  testWidgets('tilt observes touch without stealing button tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(home: Center(
      child: KayanInteractiveTilt(child: SizedBox(width: 180, height: 100,
        child: TextButton(onPressed: () => taps++, child: const Text('Action')))),
    )));
    final location = tester.getTopLeft(find.byType(KayanInteractiveTilt))
      + const Offset(20, 20);
    final gesture = await tester.startGesture(location);
    await tester.pumpAndSettle();
    final transform = tester.widget<Transform>(find.descendant(
      of: find.byType(KayanInteractiveTilt),
      matching: find.byType(Transform),
    ).first);
    expect(transform.transform.entry(0, 2).abs(), greaterThan(.001));
    expect(transform.transformHitTests, isFalse);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion leaves the card untransformed', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MediaQuery(
      data: MediaQueryData(disableAnimations: true),
      child: Center(child: KayanInteractiveTilt(
        child: SizedBox(width: 180, height: 100),
      )),
    )));
    final gesture = await tester.startGesture(
      tester.getTopLeft(find.byType(KayanInteractiveTilt)) + const Offset(20, 20),
    );
    await tester.pumpAndSettle();
    final transform = tester.widget<Transform>(find.descendant(
      of: find.byType(KayanInteractiveTilt),
      matching: find.byType(Transform),
    ).first);
    expect(transform.transform, Matrix4.identity());
    await gesture.up();
    expect(tester.takeException(), isNull);
  });
}
