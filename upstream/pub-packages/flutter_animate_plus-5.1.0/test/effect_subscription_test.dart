import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('effect subscriptions detach from a shared controller', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester, duration: 1.seconds);
    var calls = 0;
    await tester.pumpWidget(
      const SizedBox()
          .animate(controller: controller, autoPlay: false)
          .effect(duration: 1.seconds)
          .callback(duration: 500.ms, callback: (_) => calls++)
          .listen(callback: (_) => calls++)
          .toggle(builder: (_, value, child) => child),
    );
    controller.value = 0.75;
    await tester.pump();
    expect(calls, 2);
    await tester.pumpWidget(const SizedBox());
    controller.value = 0;
    controller.value = 1;
    expect(calls, 2);
    expect(controller.isAnimating, isFalse);
    controller.dispose();
  });

  testWidgets('finite loop completes its returned future at the endpoint', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester, duration: 100.ms);
    var completed = false;
    controller.loop(count: 2, reverse: true).then((_) => completed = true);
    await tester.pump();
    await tester.pump(100.ms);
    expect(controller.value, 1);
    expect(completed, isFalse);
    await tester.pump(100.ms);
    expect(controller.value, 0);
    expect(controller.isAnimating, isFalse);
    expect(completed, isTrue);
    controller.dispose();
  });

  testWidgets('disposing a finite loop leaves no delayed playback', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester, duration: 100.ms);
    controller.loop(count: 2);
    await tester.pump();
    controller.dispose();
    await tester.pump(500.ms);
    expect(tester.takeException(), isNull);
  });
}
