import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:example/recipes/playback_recipes.dart';

void main() {
  Widget presence(bool visible, {Duration delayOut = Duration.zero}) =>
      Directionality(
        textDirection: TextDirection.ltr,
        child: DelayedPresence(
          visible: visible,
          delayOut: delayOut,
          child: const SizedBox(
            key: ValueKey('retained'),
            width: 40,
            height: 40,
          ),
        ),
      );
  double opacity(WidgetTester tester) =>
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value;
  double scale(WidgetTester tester) =>
      tester.widget<Transform>(find.byType(Transform)).transform.storage[0];

  testWidgets('initially hidden presence disposes before being shown', (
    tester,
  ) async {
    await tester.pumpWidget(presence(false));
    expect(find.byKey(const ValueKey('retained')), findsNothing);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'entry waits 500ms; exit retains the child until its 300ms fade completes',
    (tester) async {
      await tester.pumpWidget(presence(true));
      await tester.pump(const Duration(milliseconds: 499));
      expect(opacity(tester), 0);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(opacity(tester), 1);
      await tester.pumpWidget(presence(false));
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.byKey(const ValueKey('retained')), findsOneWidget);
      expect(opacity(tester), closeTo(0.5, 0.01));
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.byKey(const ValueKey('retained')), findsNothing);
    },
  );

  testWidgets(
    'interruption cancels pending entry and continues from current opacity',
    (tester) async {
      await tester.pumpWidget(presence(true));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(presence(false));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const ValueKey('retained')), findsNothing);
      await tester.pumpWidget(presence(true));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 150));
      final halfway = opacity(tester);
      expect(halfway, closeTo(0.5, 0.01));
      await tester.pumpWidget(
        presence(false, delayOut: const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(opacity(tester), halfway);
      await tester.pumpWidget(presence(true));
      await tester.pump(const Duration(milliseconds: 499));
      expect(opacity(tester), halfway);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 150));
      expect(opacity(tester), closeTo(1, 0.01));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('disposing cancels delayed entry and exit timers', (
    tester,
  ) async {
    await tester.pumpWidget(presence(true));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(presence(true));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(
      presence(false, delayOut: const Duration(seconds: 1)),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'spring retargets within effect bounds and disposes while active',
    (tester) async {
      Widget build(bool selected) => SpringScale(
        selected: selected,
        child: const SizedBox(width: 40, height: 40),
      );
      await tester.pumpWidget(build(false));
      await tester.pumpWidget(build(true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(scale(tester), inInclusiveRange(0.8, 1.2));
      final current = scale(tester);
      expect(current, greaterThan(0.8));
      await tester.pumpWidget(build(false));
      expect(scale(tester), closeTo(current, 1e-9));
      await tester.pump(const Duration(milliseconds: 100));
      expect(scale(tester), inInclusiveRange(0.8, 1.2));
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'spring recipe follows reduced motion and resumes on the next target',
    (tester) async {
      Widget build(bool selected, bool reduced) => MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: SpringScale(
          selected: selected,
          child: const SizedBox(width: 40, height: 40),
        ),
      );
      await tester.pumpWidget(build(false, true));
      expect(scale(tester), .8);
      await tester.pumpWidget(build(true, true));
      expect(scale(tester), 1.2);
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(build(true, false));
      expect(scale(tester), 1.2);
      await tester.pumpWidget(build(false, false));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(scale(tester), lessThan(1.2));
      expect(scale(tester), greaterThanOrEqualTo(.8));
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('implicit selection retargets without jumping', (tester) async {
    Widget build(bool selected) => ImplicitScale(
      selected: selected,
      child: const SizedBox(width: 40, height: 40),
    );
    await tester.pumpWidget(build(false));
    await tester.pumpWidget(build(true));
    await tester.pump(const Duration(milliseconds: 100));
    final current = scale(tester);
    expect(current, greaterThan(1));
    expect(current, lessThan(1.2));
    await tester.pumpWidget(build(false));
    expect(scale(tester), closeTo(current, 1e-9));
    await tester.pump(const Duration(milliseconds: 200));
    expect(scale(tester), 1);
  });

  testWidgets('onInit can decide to play without returning a boolean', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ConditionalFade(shouldPlay: false, child: SizedBox()),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(opacity(tester), 0);
    await tester.pumpWidget(
      const ConditionalFade(
        key: ValueKey('new mount'),
        shouldPlay: true,
        child: SizedBox(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(opacity(tester), 1);
  });

  testWidgets(
    'single fade reverses to visible instead of composing opacity layers',
    (tester) async {
      await tester.pumpWidget(const FadePulse(child: SizedBox()));
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(FadeTransition), findsOneWidget);
      expect(opacity(tester), closeTo(0, 0.01));
      await tester.pump(const Duration(milliseconds: 300));
      expect(opacity(tester), closeTo(1, 0.01));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('zero shimmer padding preserves exact 86px layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Center(
        child: ExactShimmer(child: SizedBox(width: 120, height: 86)),
      ),
    );
    expect(tester.getSize(find.byType(ExactShimmer)), const Size(120, 86));
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets(
    'idle shimmer has no scheduled frames during pause and cancels on dispose',
    (tester) async {
      await tester.pumpWidget(
        const IdleShimmer(
          duration: Duration(milliseconds: 100),
          pause: Duration(seconds: 2),
          child: SizedBox(width: 120, height: 40),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 101));
      await tester.pump();
      final probeController = tester
          .widget<Animate>(find.byType(Animate))
          .controller!;
      expect(
        probeController.value,
        1,
        reason:
            'duration=${probeController.duration}; status=${probeController.status}',
      );
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pump(const Duration(milliseconds: 101));
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'entry delay and retained exit are neither interactive nor semantic',
    (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        var taps = 0;
        Widget build(bool visible) => Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: DelayedPresence(
              visible: visible,
              child: Semantics(
                label: 'Action',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => taps++,
                  child: const SizedBox(
                    key: ValueKey('action'),
                    width: 80,
                    height: 40,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpWidget(build(true));
        await tester.tap(
          find.byKey(const ValueKey('action')),
          warnIfMissed: false,
        );
        expect(taps, 0);
        expect(
          tester
              .widget<ExcludeSemantics>(find.byType(ExcludeSemantics))
              .excluding,
          isTrue,
        );
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 150));
        await tester.tapAt(
          tester.getCenter(find.byKey(const ValueKey('action'))),
        );
        expect(taps, 1);
        expect(find.bySemanticsLabel('Action'), findsOneWidget);
        await tester.pumpWidget(build(false));
        await tester.tap(
          find.byKey(const ValueKey('action')),
          warnIfMissed: false,
        );
        expect(taps, 1);
        expect(
          tester
              .widget<ExcludeSemantics>(find.byType(ExcludeSemantics))
              .excluding,
          isTrue,
        );
        await tester.pumpWidget(const SizedBox());
      } finally {
        semantics.dispose();
      }
    },
  );
}
