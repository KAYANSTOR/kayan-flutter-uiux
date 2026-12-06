import 'package:example/main.dart';
import 'package:example/recipes/sliver_demo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('overview opens the sliver recipe', (tester) async {
    await tester.pumpWidget(const MyApp());
    final link = find.widgetWithText(ListTile, 'Sliver animations');
    await tester.scrollUntilVisible(
      link,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(tester.element(link), alignment: .5);
    await tester.pump();
    await tester.tap(link);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SliverDemoPage), findsOneWidget);
    expect(find.text('List item 1'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final size in [const Size(320, 640), const Size(390, 844)]) {
    testWidgets('sections enter visibly and footer scrolls at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: SliverDemoPage()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      for (final label in ['List item 1', 'Grid 1']) {
        final bounds = tester.getRect(find.text(label));
        expect(bounds.top, greaterThanOrEqualTo(kToolbarHeight));
        expect(bounds.bottom, lessThan(size.height), reason: label);
      }
      for (final fade in tester.widgetList<SliverFadeTransition>(
        find.byType(SliverFadeTransition),
      )) {
        expect(fade.opacity.value, greaterThan(0));
        expect(fade.opacity.value, lessThan(1));
      }
      final footer = find.text('How these sections animate');
      await tester.scrollUntilVisible(
        footer,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(tester.element(footer), alignment: .2);
      await tester.pumpAndSettle();
      expect(footer.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('replay returns to the top and restarts both sections', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SliverDemoPage()));
    await tester.pumpAndSettle();
    final oldScroll = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    oldScroll.position.jumpTo(250);
    await tester.pump();
    await tester.tap(find.byTooltip('Replay sliver animations'));
    await tester.pump();
    final newScroll = tester.state<ScrollableState>(
      find.byType(Scrollable).first,
    );
    expect(newScroll, isNot(same(oldScroll)));
    expect(newScroll.position.pixels, 0);
    final fade = tester.widget<SliverFadeTransition>(
      find.byType(SliverFadeTransition).first,
    );
    expect(fade.opacity.value, 0);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 200));
    expect(fade.opacity.value, greaterThan(0));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'reduced motion leaves both sections static and replay disabled',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: SliverDemoPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Animate), findsNothing);
      expect(find.byType(SliverFadeTransition), findsNothing);
      expect(find.text('List item 1'), findsOneWidget);
      expect(find.text('Grid 1'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(
              find.byWidgetPredicate(
                (widget) =>
                    widget is IconButton &&
                    widget.tooltip == 'Replay sliver animations',
              ),
            )
            .onPressed,
        isNull,
      );
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
