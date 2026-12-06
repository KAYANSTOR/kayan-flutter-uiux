import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('transformer maps initial and updated notifier values', (
    tester,
  ) async {
    final notifier = ValueNotifier(25.0);
    final controller = AnimationController(vsync: tester);
    final adapter = ValueNotifierAdapter(
      notifier,
      transformer: (value) => value / 100,
    )..attach(controller);
    expect(controller.value, .25);
    notifier.value = 75;
    expect(controller.value, .75);
    adapter.detach();
    notifier.value = 50;
    expect(controller.value, .75);
    adapter.attach(controller);
    expect(controller.value, .5);
    adapter.detach();
    notifier.dispose();
    controller.dispose();
  });

  testWidgets('direction uses transformed progress', (tester) async {
    final notifier = ValueNotifier(50.0);
    final controller = AnimationController(vsync: tester);
    final adapter = ValueNotifierAdapter(
      notifier,
      direction: Direction.forward,
      transformer: (value) => 1 - value / 100,
    )..attach(controller);
    notifier.value = 25;
    expect(controller.value, .75);
    notifier.value = 75;
    expect(controller.value, .75);
    adapter.detach();
    notifier.dispose();
    controller.dispose();
  });

  testWidgets('transformed animated targets clamp and finish', (tester) async {
    final notifier = ValueNotifier(-100.0);
    final controller = AnimationController(vsync: tester, duration: 1.seconds);
    final adapter = ValueNotifierAdapter(
      notifier,
      animated: true,
      transformer: (value) => value / 100,
    )..attach(controller);
    expect(controller.value, 0);
    notifier.value = 200;
    await tester.pump();
    await tester.pump(500.ms);
    expect(controller.value, .5);
    await tester.pump(500.ms);
    expect(controller.value, 1);
    expect(tester.binding.transientCallbackCount, 0);
    notifier.value = -200;
    await tester.pump();
    await tester.pump(1.seconds);
    expect(controller.value, 0);
    expect(tester.binding.transientCallbackCount, 0);
    adapter.detach();
    notifier.dispose();
    controller.dispose();
  });

  testWidgets('non-finite transformation rejects attachment and updates', (
    tester,
  ) async {
    for (final invalid in [
      double.nan,
      double.infinity,
      double.negativeInfinity,
    ]) {
      final notifier = ValueNotifier(0.0);
      final controller = AnimationController(vsync: tester, value: .3);
      var output = invalid;
      final adapter = ValueNotifierAdapter(
        notifier,
        transformer: (_) => output,
      );
      expect(() => adapter.attach(controller), throwsArgumentError);
      expect(controller.value, .3);
      output = .4;
      adapter.attach(controller);
      expect(controller.value, .4);
      output = invalid;
      notifier.value = 1;
      expect(tester.takeException(), isArgumentError);
      expect(controller.value, .4);
      output = .7;
      notifier.value = 2;
      expect(controller.value, .7);
      adapter.detach();
      notifier.dispose();
      controller.dispose();
    }
  });

  testWidgets(
    'omitting transformer preserves raw values for controller bounds',
    (tester) async {
      final notifier = ValueNotifier(2.0);
      final controller = AnimationController(
        vsync: tester,
        lowerBound: -10,
        upperBound: 10,
      );
      final adapter = ValueNotifierAdapter(notifier)..attach(controller);
      expect(controller.value, 2);
      notifier.value = -3;
      expect(controller.value, -3);
      adapter.detach();
      notifier.dispose();
      controller.dispose();
    },
  );
}
