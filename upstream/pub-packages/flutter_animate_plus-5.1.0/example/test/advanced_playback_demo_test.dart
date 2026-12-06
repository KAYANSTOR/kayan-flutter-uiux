import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:example/recipes/advanced_playback_demo.dart';

void main() {
  testWidgets('first-frame comparison and initialization gate', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AdvancedPlaybackDemo()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Pre-render zero-duration result'),
      250,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text('First frame: hidden (opacity 0).'), findsOneWidget);
    await tester.tap(find.text('Pre-render zero-duration result'));
    await tester.pumpAndSettle();
    expect(find.text('First frame: visible (opacity 1).'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Allow initial playback'),
      -250,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await Scrollable.ensureVisible(
      tester.element(find.text('Allow initial playback')),
      alignment: .5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Allow initial playback'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<FadeTransition>(find.byType(FadeTransition))
          .any((fade) => fade.opacity.value == .25),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });
  testWidgets('compact reduced-motion page has static previews', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: AdvancedPlaybackDemo(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<IconButton>(
            find.byWidgetPredicate(
              (w) => w is IconButton && w.tooltip == 'Replay examples',
            ),
          )
          .onPressed,
      isNull,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.binding.transientCallbackCount, 0);
  });
}
