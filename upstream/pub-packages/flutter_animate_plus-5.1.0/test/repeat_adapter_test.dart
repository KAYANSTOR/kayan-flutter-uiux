import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

const run = Duration(milliseconds: 100);
const gap = Duration(seconds: 2);

Future<void> start(
  WidgetTester tester, [
  Duration wait = const Duration(milliseconds: 1),
]) async {
  await tester.pump(wait);
  await tester.pump(); // The first ticker frame has zero elapsed time.
}

Future<void> finish(WidgetTester tester, [Duration duration = run]) async {
  await tester.pump(duration + const Duration(milliseconds: 1));
}

Widget sample(
  AnimationController c,
  Adapter adapter, {
  VoidCallback? callback,
  VoidCallback? complete,
  Duration effectDelay = Duration.zero,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: const SizedBox(width: 20, height: 20)
      .animate(
        controller: c,
        adapter: adapter,
        onComplete: (_) => complete?.call(),
      )
      .callback(callback: (_) => callback?.call(), duration: Duration.zero)
      .fade(duration: run, delay: effectDelay),
);

void main() {
  testWidgets(
    'time-zero callbacks mount before playback and pauses have no ticker',
    (tester) async {
      final c = AnimationController(vsync: tester, duration: run);
      final adapter = RepeatAdapter(pause: gap, count: 2);
      int callbacks = 0, completed = 0;
      await tester.pumpWidget(
        sample(
          c,
          adapter,
          callback: () => callbacks++,
          complete: () => completed++,
        ),
      );
      expect(callbacks, 0);
      await start(tester);
      expect(callbacks, 1);
      await finish(tester);
      expect(completed, 1);
      expect(c.value, 1);
      expect(c.isAnimating, isFalse);
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
      int updates = 0;
      c.addListener(() => updates++);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(updates, 0);
      expect(c.value, 1);
      expect(tester.binding.hasScheduledFrame, isFalse);
      await start(tester, const Duration(milliseconds: 500));
      await finish(tester);
      expect(completed, 2);
      expect(callbacks, 2);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(gap * 2);
      expect(c.isAnimating, isFalse);
      c.value = .3;
      expect(c.value, .3);
      c.dispose();
    },
  );

  testWidgets('reverse counts one-direction runs and ends after return', (
    tester,
  ) async {
    final c = AnimationController(vsync: tester, duration: run);
    final adapter = RepeatAdapter(pause: gap, reverse: true, count: 2);
    int completed = 0;
    await tester.pumpWidget(sample(c, adapter, complete: () => completed++));
    await start(tester);
    await finish(tester);
    expect(c.value, 1);
    await start(tester, gap);
    expect(c.status, AnimationStatus.reverse);
    await finish(tester);
    expect(c.value, 0);
    expect(c.status, AnimationStatus.dismissed);
    expect(completed, 1);
    await tester.pump(gap * 2);
    expect(c.isAnimating, isFalse);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('count zero does not require a duration or schedule playback', (
    tester,
  ) async {
    final c = AnimationController(vsync: tester);
    final adapter = RepeatAdapter(pause: Duration.zero, count: 0);
    adapter.attach(c);
    await tester.pump(gap);
    expect(c.value, 0);
    expect(c.isAnimating, isFalse);
    expect(tester.binding.transientCallbackCount, 0);
    adapter.detach();
    c.dispose();
  });

  testWidgets(
    'initial delay is idle and period overrides controller duration',
    (tester) async {
      final c = AnimationController(
        vsync: tester,
        duration: const Duration(seconds: 8),
      );
      final adapter = RepeatAdapter(
        pause: gap,
        initialDelay: gap,
        period: run,
        count: 1,
      );
      adapter.attach(c);
      await tester.pump(const Duration(seconds: 1));
      expect(c.isAnimating, isFalse);
      expect(c.value, 0);
      expect(tester.binding.transientCallbackCount, 0);
      await start(tester, const Duration(seconds: 1));
      await finish(tester);
      expect(c.value, 1);
      expect(c.isAnimating, isFalse);
      expect(c.duration, const Duration(seconds: 8));
      await tester.pump(gap * 2);
      expect(c.value, 1);
      adapter.detach();
      c.dispose();
    },
  );

  testWidgets('detach during run stops only playback and allows reattach', (
    tester,
  ) async {
    final c = AnimationController(
      vsync: tester,
      duration: run,
      reverseDuration: gap,
    );
    final adapter = RepeatAdapter(pause: gap);
    adapter.attach(c);
    await start(tester);
    await tester.pump(const Duration(milliseconds: 40));
    final value = c.value;
    expect(value, greaterThan(0));
    adapter.detach();
    await tester.pump(gap * 2);
    expect(c.value, value);
    expect(c.isAnimating, isFalse);
    expect(c.duration, run);
    expect(c.reverseDuration, gap);
    adapter.attach(c);
    expect(c.value, 0);
    await start(tester);
    await finish(tester);
    expect(c.value, 1);
    adapter.detach();
    c.value = .4;
    expect(c.value, .4);
    c.dispose();
  });

  testWidgets('widget disposal during pause cancels infinite repetition', (
    tester,
  ) async {
    final c = AnimationController(vsync: tester, duration: run);
    final adapter = RepeatAdapter(pause: gap);
    await tester.pumpWidget(sample(c, adapter));
    await start(tester);
    await finish(tester);
    await tester.pumpWidget(const SizedBox());
    c.value = .4;
    await tester.pump(gap * 2);
    expect(c.value, .4);
    expect(c.isAnimating, isFalse);
    c.dispose();
  });

  testWidgets('replacing an adapter cancels its scheduled restart', (
    tester,
  ) async {
    final c = AnimationController(vsync: tester, duration: run);
    await tester.pumpWidget(sample(c, RepeatAdapter(pause: gap)));
    await start(tester);
    await finish(tester);
    await tester.pumpWidget(sample(c, ValueAdapter(.25)));
    await tester.pump(gap * 2);
    expect(c.value, .25);
    expect(c.isAnimating, isFalse);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('onComplete can detach without leaving a timer', (tester) async {
    final c = AnimationController(vsync: tester, duration: run);
    final adapter = RepeatAdapter(pause: gap);
    await tester.pumpWidget(sample(c, adapter, complete: adapter.detach));
    await start(tester);
    await finish(tester);
    c.value = .6;
    await tester.pump(gap * 2);
    expect(c.value, .6);
    expect(c.isAnimating, isFalse);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('onComplete taking controller control suppresses stale restart', (
    tester,
  ) async {
    final c = AnimationController(vsync: tester, duration: run);
    final adapter = RepeatAdapter(pause: gap);
    await tester.pumpWidget(sample(c, adapter, complete: () => c.value = .5));
    await start(tester);
    await finish(tester);
    await tester.pump(gap * 2);
    expect(c.value, .5);
    expect(c.isAnimating, isFalse);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('effect delays retain active timeline semantics', (tester) async {
    final c = AnimationController(vsync: tester, duration: run);
    final adapter = RepeatAdapter(pause: gap, count: 1);
    await tester.pumpWidget(sample(c, adapter, effectDelay: gap));
    await start(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(c.isAnimating, isTrue);
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    expect(
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value,
      0,
    );
    await tester.pumpWidget(const SizedBox());
    expect(c.isAnimating, isFalse);
    c.dispose();
  });

  test('rejects negative waits, nonpositive period and negative count', () {
    expect(() => RepeatAdapter(pause: -gap), throwsArgumentError);
    expect(
      () => RepeatAdapter(pause: gap, initialDelay: -gap),
      throwsArgumentError,
    );
    expect(
      () => RepeatAdapter(pause: gap, period: Duration.zero),
      throwsArgumentError,
    );
    expect(() => RepeatAdapter(pause: gap, period: -gap), throwsArgumentError);
    expect(() => RepeatAdapter(pause: gap, count: -1), throwsArgumentError);
  });

  testWidgets('rejects absent or zero controller duration before attaching', (
    tester,
  ) async {
    final c = AnimationController(vsync: tester);
    final adapter = RepeatAdapter(pause: gap);
    expect(() => adapter.attach(c), throwsArgumentError);
    c.duration = Duration.zero;
    expect(() => adapter.attach(c), throwsArgumentError);
    c.duration = run;
    adapter.attach(c);
    adapter.detach();
    c.dispose();
  });
  testWidgets('infinite zero-pause repetition preserves forward callbacks', (
    tester,
  ) async {
    final c = AnimationController(vsync: tester, duration: run);
    final adapter = RepeatAdapter(pause: Duration.zero);
    final directions = <bool>[];
    int play = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: const SizedBox()
            .animate(
              controller: c,
              adapter: adapter,
              autoPlay: false,
              onPlay: (_) => play++,
            )
            .callback(duration: Duration.zero, callback: directions.add)
            .fade(duration: run),
      ),
    );
    await start(tester);
    for (int i = 0; i < 3; i++) {
      await finish(tester);
      await start(tester);
    }
    expect(directions, [false, false, false, false]);
    expect(play, 0);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });

  testWidgets('respects reduced motion and controller animation behavior', (
    tester,
  ) async {
    tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );
    final normal = AnimationController(
      vsync: tester,
      duration: const Duration(seconds: 1),
    );
    final preserve = AnimationController(
      vsync: tester,
      duration: const Duration(seconds: 1),
      animationBehavior: AnimationBehavior.preserve,
    );
    final a = RepeatAdapter(pause: gap, count: 1);
    final b = RepeatAdapter(pause: gap, count: 1);
    a.attach(normal);
    b.attach(preserve);
    await start(tester);
    await tester.pump(const Duration(milliseconds: 60));
    expect(normal.isCompleted, isTrue);
    expect(preserve.isAnimating, isTrue);
    expect(preserve.value, closeTo(.06, .001));
    a.detach();
    b.detach();
    normal.dispose();
    preserve.dispose();
  });

  testWidgets('reverse run preserves effect reverseCurve', (tester) async {
    final c = AnimationController(vsync: tester, duration: run);
    final adapter = RepeatAdapter(pause: gap, reverse: true, count: 2);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: const SizedBox()
            .animate(controller: c, adapter: adapter)
            .fade(
              duration: run,
              curve: Curves.linear,
              reverseCurve: Curves.easeIn,
            ),
      ),
    );
    await start(tester);
    await finish(tester);
    await start(tester, gap);
    await tester.pump(const Duration(milliseconds: 50));
    expect(c.status, AnimationStatus.reverse);
    expect(c.value, closeTo(.5, .001));
    final opacity = tester
        .widget<FadeTransition>(find.byType(FadeTransition))
        .opacity
        .value;
    expect(opacity, closeTo(Curves.easeIn.transform(.5), .001));
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
}
