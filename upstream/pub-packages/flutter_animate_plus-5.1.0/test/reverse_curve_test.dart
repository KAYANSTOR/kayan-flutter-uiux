import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

class _Controller extends AnimationController {
  _Controller()
    : super(vsync: const TestVSync(), duration: const Duration(seconds: 1));
  final statusListeners = <AnimationStatusListener>{};
  final valueListeners = <VoidCallback>{};
  @override
  void addStatusListener(AnimationStatusListener listener) {
    statusListeners.add(listener);
    super.addStatusListener(listener);
  }

  @override
  void removeStatusListener(AnimationStatusListener listener) {
    statusListeners.remove(listener);
    super.removeStatusListener(listener);
  }

  @override
  void addListener(VoidCallback listener) {
    valueListeners.add(listener);
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    valueListeners.remove(listener);
    super.removeListener(listener);
  }
}

void main() {
  testWidgets(
    'reverse curve matches SDK across turns, endpoints and rebuilds',
    (tester) async {
      final controller = _Controller();
      final reference = CurvedAnimation(
        parent: controller,
        curve: Curves.easeIn,
        reverseCurve: Curves.easeOut,
      );
      addTearDown(() {
        reference.dispose();
        controller.dispose();
      });
      Widget build() => const SizedBox()
          .animate(controller: controller, autoPlay: false)
          .fade(
            duration: const Duration(seconds: 1),
            curve: Curves.easeIn,
            reverseCurve: Curves.easeOut,
          );
      double opacity() => tester
          .widget<FadeTransition>(find.byType(FadeTransition))
          .opacity
          .value;
      await tester.pumpWidget(build());
      expect(opacity(), 0);
      controller.forward();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(opacity(), closeTo(reference.value, 1e-9));
      controller.reverse();
      expect(opacity(), closeTo(reference.value, 1e-9));
      await tester.pump(const Duration(milliseconds: 100));
      expect(opacity(), closeTo(reference.value, 1e-9));
      await tester.pumpWidget(build());
      expect(opacity(), closeTo(reference.value, 1e-9));
      await tester.pump(const Duration(seconds: 1));
      expect(opacity(), 0);
      controller.value = 1;
      controller.reverse();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        opacity(),
        closeTo(Curves.easeOut.transform(controller.value), 1e-9),
      );
      controller.forward();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(build());
      expect(opacity(), closeTo(reference.value, 1e-9));
      await tester.pump(const Duration(seconds: 1));
      expect(opacity(), 1);
      controller.stop();
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('reverse curve inherits across effects with interval timing', (
    tester,
  ) async {
    final controller = _Controller();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      const SizedBox()
          .animate(controller: controller, autoPlay: false)
          .fade(
            delay: const Duration(milliseconds: 200),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeIn,
            reverseCurve: Curves.easeOut,
          )
          .scaleXY(),
    );
    controller.value = 1;
    controller.reverse();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final expected = Curves.easeOut.transform((controller.value - 0.2) / 0.8);
    expect(
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value,
      closeTo(expected, 1e-9),
    );
    expect(
      tester.widget<Transform>(find.byType(Transform)).transform.storage[0],
      closeTo(expected, 1e-9),
    );
    controller.stop();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reverse wrappers detach all external controller subscriptions', (
    tester,
  ) async {
    final controller = _Controller();
    addTearDown(controller.dispose);
    int? statusCount;
    int? valueCount;
    for (var i = 0; i < 15; i++) {
      await tester.pumpWidget(
        const SizedBox()
            .animate(controller: controller, autoPlay: false)
            .fade(reverseCurve: Curves.easeOut)
            .scaleXY()
            .slideX(),
      );
      statusCount ??= controller.statusListeners.length;
      valueCount ??= controller.valueListeners.length;
      expect(controller.statusListeners.length, statusCount);
      expect(controller.valueListeners.length, valueCount);
    }
    controller.stop();
    await tester.pumpWidget(const SizedBox());
    expect(controller.statusListeners, isEmpty);
    expect(controller.valueListeners, isEmpty);
    controller.value = 0.5;
    expect(tester.takeException(), isNull);
  });

  testWidgets('listen uses reverse curve while preserving interval clamp', (
    tester,
  ) async {
    final controller = _Controller();
    addTearDown(controller.dispose);
    final values = <double>[];
    await tester.pumpWidget(
      const SizedBox()
          .animate(controller: controller, autoPlay: false)
          .listen(
            duration: const Duration(seconds: 1),
            curve: Curves.easeIn,
            reverseCurve: Curves.easeOut,
            callback: values.add,
          ),
    );
    controller.value = 1;
    controller.reverse();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      values.last,
      closeTo(Curves.easeOut.transform(controller.value), 1e-9),
    );
    controller.stop();
    await tester.pumpWidget(const SizedBox());
    expect(controller.statusListeners, isEmpty);
    expect(controller.valueListeners, isEmpty);
  });

  testWidgets('then can override inherited reverse curve', (tester) async {
    final controller = _Controller();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      const SizedBox()
          .animate(controller: controller, autoPlay: false)
          .effect(
            duration: const Duration(milliseconds: 200),
            reverseCurve: Curves.easeOut,
          )
          .then(reverseCurve: Curves.linear)
          .fade(
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeIn,
          ),
    );
    controller.value = 1;
    controller.reverse();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value,
      closeTo(0.5, 1e-9),
    );
    controller.stop();
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('repeat reverse follows SDK direction semantics', (tester) async {
    final controller = _Controller();
    final reference = CurvedAnimation(
      parent: controller,
      curve: Curves.easeIn,
      reverseCurve: Curves.easeOut,
    );
    addTearDown(() {
      reference.dispose();
      controller.dispose();
    });
    await tester.pumpWidget(
      const SizedBox()
          .animate(controller: controller, autoPlay: false)
          .fade(
            duration: const Duration(seconds: 1),
            curve: Curves.easeIn,
            reverseCurve: Curves.easeOut,
          ),
    );
    controller.repeat(reverse: true);
    await tester.pump();
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester
            .widget<FadeTransition>(find.byType(FadeTransition))
            .opacity
            .value,
        closeTo(reference.value, 1e-9),
      );
    }
    controller.stop();
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('unmount clears direction history before a fresh mount', (
    tester,
  ) async {
    final controller = _Controller();
    addTearDown(controller.dispose);
    Widget build() => const SizedBox()
        .animate(controller: controller, autoPlay: false)
        .fade(
          duration: const Duration(seconds: 1),
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        );
    await tester.pumpWidget(build());
    controller.forward();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    controller.reverse();
    await tester.pump(const Duration(milliseconds: 100));
    controller.stop();
    await tester.pumpWidget(const SizedBox());
    expect(controller.statusListeners, isEmpty);
    await tester.pumpWidget(build());
    expect(
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value,
      closeTo(Curves.easeOut.transform(controller.value), 1e-9),
    );
    await tester.pumpWidget(const SizedBox());
  });
}
