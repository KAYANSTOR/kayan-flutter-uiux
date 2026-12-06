import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('#150 paused declarative loop does not emit invalid warnings', (
    tester,
  ) async {
    final messages = <String>[];
    final originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) messages.add(message);
    };
    addTearDown(() => debugPrint = originalDebugPrint);
    try {
      late AnimationController controller;
      var plays = 0;
      Widget build(bool enabled) => const SizedBox()
          .animate(
            autoPlay: enabled,
            delay: const Duration(milliseconds: 50),
            onInit: (value) => controller = value,
            onPlay: (value) {
              plays++;
              value.repeat(reverse: true);
            },
          )
          .scaleXY(
            begin: 0.8,
            end: 1,
            duration: const Duration(milliseconds: 100),
          );

      await tester.pumpWidget(build(false));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(build(false));
      expect(plays, 0);
      expect(controller.isAnimating, isFalse);
      expect(messages, isEmpty);

      await tester.pumpWidget(build(true));
      await tester.pump(const Duration(milliseconds: 125));
      expect(plays, 1);
      expect(controller.isAnimating, isTrue);
      await tester.pumpWidget(build(false));
      final stopped = controller.value;
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.isAnimating, isFalse);
      expect(controller.value, stopped);
      await tester.pumpWidget(build(true));
      expect(plays, 2);
      expect(controller.isAnimating, isTrue);
      expect(messages, isEmpty);
      await tester.pumpWidget(const SizedBox());
    } finally {
      debugPrint = originalDebugPrint;
    }
  });

  test('#150 warnings remain for ignored controller and delay arguments', () {
    final messages = <String>[];
    final originalDebugPrint = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) messages.add(message);
    };
    addTearDown(() => debugPrint = originalDebugPrint);
    final controller = AnimationController(vsync: const TestVSync());
    addTearDown(controller.dispose);
    Animate(controller: controller, onInit: (_) {});
    Animate(target: 1, delay: const Duration(milliseconds: 1));
    Animate(value: 0.5, delay: const Duration(milliseconds: 1));
    final adapter = ValueAdapter(0.5);
    addTearDown(adapter.notifier.dispose);
    Animate(adapter: adapter, delay: const Duration(milliseconds: 1));
    expect(messages.any((line) => line.contains('Animate.controller')), isTrue);
    expect(messages.any((line) => line.contains('Animate.target')), isTrue);
    expect(messages.any((line) => line.contains('Animate.value')), isTrue);
    expect(messages.any((line) => line.contains('Animate.adapter')), isTrue);
  });

  for (final scenario in [
    (waitForClose: true, resetOnOpen: false),
    (waitForClose: false, resetOnOpen: false),
    (waitForClose: false, resetOnOpen: true),
  ]) {
    final waitForClose = scenario.waitForClose;
    final resetOnOpen = scenario.resetOnOpen;
    testWidgets(
      '#144 seven targets after ${waitForClose ? 'complete' : 'partial'} close (reset: $resetOnOpen)',
      (tester) async {
        final controllers = <int, AnimationController>{};
        Widget build(bool opened) => Column(
          children: List.generate(
            7,
            (i) => const SizedBox(width: 20, height: 20)
                .animate(
                  target: opened ? 1 : 0,
                  value: resetOnOpen && opened ? 0 : null,
                  delay: Duration(milliseconds: i * 500),
                  onInit: (controller) => controllers[i] = controller,
                )
                .scaleXY(
                  delay: Duration(milliseconds: i * 500),
                  duration: const Duration(milliseconds: 200),
                ),
          ),
        );
        List<double> scales() => tester
            .widgetList<Transform>(find.byType(Transform))
            .map((transform) => transform.transform.storage[0])
            .toList();

        await tester.pumpWidget(build(false));
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pumpWidget(build(true));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        final firstOpening = scales();
        expect(firstOpening.first, closeTo(1, 0.0001));
        expect(firstOpening.skip(1), everyElement(lessThan(0.001)));
        await tester.pump(const Duration(milliseconds: 3000));
        expect(scales(), everyElement(closeTo(1, 0.0001)));

        await tester.pumpWidget(build(false));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        // All buttons become invisible together, but their timelines still
        // have different amounts of effect delay left to traverse backward.
        expect(scales(), everyElement(lessThan(0.001)));
        expect(controllers[6]!.value, greaterThan(0));
        if (waitForClose) {
          await tester.pump(const Duration(milliseconds: 3000));
          expect(controllers.values.map((c) => c.value), everyElement(0));
        }
        await tester.pumpWidget(build(true));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        if (waitForClose || resetOnOpen) {
          expect(scales(), firstOpening);
        } else {
          // Original report: reopening before the reverse timeline completes
          // traverses only its remaining distance, so all buttons appear.
          expect(scales(), everyElement(closeTo(1, 0.0001)));
        }
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
