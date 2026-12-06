import 'package:example/recipes/visibility_demo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  setUp(
    () => VisibilityDetectorController.instance.updateInterval = Duration.zero,
  );
  tearDown(
    () => VisibilityDetectorController.instance.updateInterval = const Duration(
      milliseconds: 500,
    ),
  );
  testWidgets('lazy rows wait for visibility and history survives disposal', (
    tester,
  ) async {
    final seen = <Object>{};
    final plays = <int>[];
    final scroll = ScrollController();
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 250,
            height: 200,
            child: ListView.builder(
              controller: scroll,
              itemExtent: 100,
              itemCount: 30,
              itemBuilder: (_, index) => OnceVisible(
                key: ValueKey(index),
                id: index,
                history: seen,
                onPlayed: () => plays.add(index),
                child: Text('Row $index'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(plays, containsAll([0, 1]));
    expect(plays, isNot(contains(10)));
    scroll.jumpTo(1000);
    await tester.pumpAndSettle();
    expect(plays, contains(10));
    expect(find.text('Row 0'), findsNothing);
    scroll.jumpTo(0);
    await tester.pumpAndSettle();
    expect(plays.where((id) => id == 0).length, 1);
    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byKey(const ValueKey(0)),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 1);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    scroll.dispose();
  });
  testWidgets('reduced motion renders static visible content', (tester) async {
    var plays = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: OnceVisible(
            id: 'a',
            history: {},
            onPlayed: () => plays++,
            child: const Text('Visible'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Visible'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(OnceVisible),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
    expect(plays, 0);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
