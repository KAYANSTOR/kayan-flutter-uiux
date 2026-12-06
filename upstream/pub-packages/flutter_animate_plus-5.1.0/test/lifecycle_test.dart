import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('disposing cancels delayed playback', (tester) async {
    var played = 0;
    final controller = AnimationController(vsync: const TestVSync());
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      const SizedBox()
          .animate(
            controller: controller,
            delay: 1.seconds,
            onPlay: (_) => played++,
          )
          .fade(),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(2.seconds);
    expect(played, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'unmounting leaves external controller usable without callbacks',
    (tester) async {
      final controller = AnimationController(vsync: const TestVSync());
      addTearDown(controller.dispose);
      var completed = 0;
      await tester.pumpWidget(
        const SizedBox()
            .animate(
              controller: controller,
              autoPlay: false,
              onComplete: (_) => completed++,
            )
            .fade(),
      );
      await tester.pumpWidget(const SizedBox());
      controller.value = 1;
      expect(completed, 0);
      expect(controller.value, 1);
    },
  );

  testWidgets(
    'replacing external controller removes previous status listener',
    (tester) async {
      final first = AnimationController(vsync: const TestVSync());
      final second = AnimationController(vsync: const TestVSync());
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      var completed = 0;
      Widget animation(AnimationController controller) => const SizedBox()
          .animate(
            controller: controller,
            autoPlay: false,
            onComplete: (_) => completed++,
          )
          .fade();
      await tester.pumpWidget(animation(first));
      await tester.pumpWidget(animation(second));
      first.value = 1;
      expect(completed, 0);
      second.value = 1;
      expect(completed, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('controllers can switch internal to external to internal', (
    tester,
  ) async {
    final external = AnimationController(vsync: const TestVSync());
    addTearDown(external.dispose);
    var initialized = 0;
    var completed = 0;
    Widget animation(AnimationController? controller) => const SizedBox()
        .animate(
          controller: controller,
          autoPlay: false,
          onInit: controller == null ? (_) => initialized++ : null,
          onComplete: (_) => completed++,
        )
        .fade();
    await tester.pumpWidget(animation(null));
    await tester.pumpWidget(animation(external));
    await tester.pumpWidget(animation(null));
    expect(tester.takeException(), isNull);
    expect(initialized, 2);
    external.value = 1;
    expect(completed, 0);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('an updated target cancels pending delayed playback', (
    tester,
  ) async {
    var completed = 0;
    Widget animation(double? target) => const SizedBox()
        .animate(
          delay: 1.seconds,
          target: target,
          onComplete: (_) => completed++,
        )
        .fade(duration: 100.ms);
    await tester.pumpWidget(animation(null));
    await tester.pumpWidget(animation(1));
    await tester.pump();
    await tester.pump(101.ms);
    expect(completed, 1);
    await tester.pump(2.seconds);
    expect(completed, 1);
    expect(tester.takeException(), isNull);
  });
  testWidgets('zero-duration callbacks run init then play then complete', (
    tester,
  ) async {
    final events = <String>[];
    await tester.pumpWidget(
      const SizedBox()
          .animate(
            onInit: (_) => events.add('init'),
            onPlay: (_) => events.add('play'),
            onComplete: (_) => events.add('complete'),
          )
          .fade(duration: Duration.zero),
    );
    await tester.pump(1.ms);
    expect(events, ['init', 'play', 'complete']);
  });

  testWidgets('onPlay can still stop playback before it advances', (
    tester,
  ) async {
    late AnimationController controller;
    await tester.pumpWidget(
      const SizedBox()
          .animate(
            onInit: (value) => controller = value,
            onPlay: (value) => value.stop(),
          )
          .fade(duration: 100.ms),
    );
    await tester.pump(1.ms);
    await tester.pump(200.ms);
    expect(controller.value, 0);
    expect(controller.isAnimating, isFalse);
  });

  testWidgets('onPlay can replace playback with a repeating animation', (
    tester,
  ) async {
    late AnimationController controller;
    await tester.pumpWidget(
      const SizedBox()
          .animate(
            onInit: (value) => controller = value,
            onPlay: (value) => value.repeat(reverse: true),
          )
          .fade(duration: 100.ms),
    );
    await tester.pump(1.ms);
    await tester.pump(50.ms);
    expect(controller.value, closeTo(.5, .02));
    await tester.pump(100.ms);
    expect(controller.value, closeTo(.5, .02));
    expect(controller.isAnimating, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('initial target ignores global delay', (tester) async {
    late AnimationController controller;
    await tester.pumpWidget(
      const SizedBox()
          .animate(
            delay: 1.seconds,
            target: 1,
            onInit: (value) => controller = value,
          )
          .fade(duration: 100.ms),
    );
    await tester.pump(1.ms);
    await tester.pump(101.ms);
    expect(controller.value, 1);
  });

  testWidgets('initial value ignores global delay when autoplaying', (
    tester,
  ) async {
    late AnimationController controller;
    await tester.pumpWidget(
      const SizedBox()
          .animate(
            delay: 1.seconds,
            value: .5,
            onInit: (value) => controller = value,
          )
          .fade(duration: 100.ms),
    );
    await tester.pump(1.ms);
    await tester.pump(101.ms);
    expect(controller.value, 1);
  });

  testWidgets('autoplay updates start and stop an existing animation', (
    tester,
  ) async {
    late AnimationController controller;
    var plays = 0;
    Widget animation(bool autoPlay) => const SizedBox()
        .animate(
          autoPlay: autoPlay,
          onInit: (value) => controller = value,
          onPlay: autoPlay ? (_) => plays++ : null,
        )
        .fade(duration: 1.seconds);
    await tester.pumpWidget(animation(false));
    await tester.pump(1.ms);
    expect(controller.isAnimating, isFalse);
    await tester.pumpWidget(animation(true));
    await tester.pump(200.ms);
    expect(controller.value, greaterThan(0));
    expect(plays, 1);
    await tester.pumpWidget(animation(false));
    final paused = controller.value;
    await tester.pump(500.ms);
    expect(controller.value, paused);
    expect(controller.isAnimating, isFalse);
    await tester.pumpWidget(animation(true));
    expect(plays, 2);
    expect(controller.isAnimating, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
