import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

const description = SpringDescription(mass: 1, stiffness: 180, damping: 20);

Widget sample(
  SpringAdapter adapter, {
  AnimateCallback? onInit,
  AnimateCallback? onPlay,
  AnimateCallback? onComplete,
  ValueChanged<bool>? callback,
  AnimationController? controller,
  Curve curve = Curves.linear,
  Curve? reverseCurve,
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: const SizedBox(width: 20, height: 20)
      .animate(
        adapter: adapter,
        controller: controller,
        onInit: onInit,
        onPlay: onPlay,
        onComplete: onComplete,
      )
      .fade(
        duration: const Duration(seconds: 1),
        curve: curve,
        reverseCurve: reverseCurve,
      )
      .callback(duration: Duration.zero, callback: callback ?? (_) {}),
);

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pumpAndSettle(const Duration(milliseconds: 16));
}

void main() {
  test('invalid progress, physics and tolerance fail at runtime', () {
    for (final value in [-.01, 1.01, double.nan, double.infinity]) {
      expect(() => SpringAdapter(target: value), throwsArgumentError);
      expect(() => SpringAdapter(initialValue: value), throwsArgumentError);
    }
    for (final value in [0.0, -1.0, double.nan, double.infinity]) {
      expect(
        () => SpringAdapter(
          spring: SpringDescription(mass: value, stiffness: 180, damping: 20),
        ),
        throwsArgumentError,
      );
      expect(
        () => SpringAdapter(
          spring: SpringDescription(mass: 1, stiffness: value, damping: 20),
        ),
        throwsArgumentError,
      );
      expect(
        () => SpringAdapter(
          spring: SpringDescription(mass: 1, stiffness: 180, damping: value),
        ),
        throwsArgumentError,
      );
      expect(
        () => SpringAdapter(tolerance: Tolerance(distance: value)),
        throwsArgumentError,
      );
      expect(
        () => SpringAdapter(tolerance: Tolerance(velocity: value)),
        throwsArgumentError,
      );
      expect(
        () => SpringAdapter(tolerance: Tolerance(time: value)),
        throwsArgumentError,
      );
    }
  });

  testWidgets('default mount is settled with no ticker or completion', (
    tester,
  ) async {
    final adapter = SpringAdapter(target: .4);
    late AnimationController controller;
    int completed = 0;
    await tester.pumpWidget(
      sample(
        adapter,
        onInit: (c) => controller = c,
        onComplete: (_) => completed++,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(controller.value, .4);
    expect(controller.isAnimating, isFalse);
    expect(completed, 0);
    expect(tester.binding.transientCallbackCount, 0);
    expect(
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value,
      .4,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'initial transition waits for mounted listeners and completes exactly',
    (tester) async {
      final adapter = SpringAdapter(target: 1, initialValue: 0);
      late AnimationController controller;
      int played = 0, completed = 0, callbacks = 0;
      await tester.pumpWidget(
        sample(
          adapter,
          onInit: (c) => controller = c,
          onPlay: (_) => played++,
          onComplete: (_) => completed++,
          callback: (_) => callbacks++,
        ),
      );
      expect(controller.value, 0);
      expect(callbacks, 0);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      expect(callbacks, 1);
      await settle(tester);
      expect(controller.value, 1);
      expect(controller.status, AnimationStatus.completed);
      expect(controller.velocity, 0);
      expect(completed, 1);
      // Existing callback loop heuristics are not event-once semantics for a
      // spring's nonmonotonic motion, even though settlement happens once.
      expect(callbacks, greaterThan(1));
      expect(played, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'uses Flutter spring samples and preserves position and velocity on retarget',
    (tester) async {
      final controller = AnimationController(vsync: tester);
      final adapter = SpringAdapter();
      adapter.attach(controller);
      adapter.target = 1;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final expected = SpringSimulation(description, 0, 1, 0);
      expect(controller.value, closeTo(expected.x(.08), 1e-9));
      expect(controller.velocity, closeTo(expected.dx(.08), 1e-9));
      final position = controller.value, velocity = controller.velocity;
      adapter.target = .2;
      expect(controller.value, position);
      expect(controller.velocity, closeTo(velocity, 1e-9));
      expect(controller.status, AnimationStatus.reverse);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      final retarget = SpringSimulation(description, position, .2, velocity);
      expect(controller.value, closeTo(retarget.x(.04), 1e-9));
      await settle(tester);
      expect(controller.value, .2);
      expect(controller.status, AnimationStatus.dismissed);
      adapter.detach();
      controller.dispose();
    },
  );

  testWidgets(
    'overshoot remains safe for fade and velocity is zero on clipped plateau',
    (tester) async {
      final adapter = SpringAdapter(
        spring: const SpringDescription(mass: 1, stiffness: 180, damping: 4),
      );
      late AnimationController controller;
      await tester.pumpWidget(sample(adapter, onInit: (c) => controller = c));
      adapter.target = 1;
      await tester.pump();
      var sawPlateau = false;
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(controller.value, inInclusiveRange(0, 1));
        expect(tester.takeException(), isNull);
        if (controller.value == 1 && controller.isAnimating) {
          sawPlateau = true;
          expect(controller.velocity, 0);
          adapter.target = .25;
          expect(controller.value, 1);
          expect(controller.velocity, closeTo(0, 1e-9));
          break;
        }
      }
      expect(sawPlateau, isTrue);
      await settle(tester);
      expect(controller.value, .25);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'overdamped forward progress is monotonic and does not use effect duration',
    (tester) async {
      final controller = AnimationController(
        vsync: tester,
        duration: Duration.zero,
      );
      final adapter = SpringAdapter(
        spring: const SpringDescription(mass: 1, stiffness: 180, damping: 40),
      );
      adapter.attach(controller);
      adapter.target = 1;
      await tester.pump();
      var previous = controller.value;
      for (var i = 0; i < 25; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(controller.value, inInclusiveRange(previous, 1));
        previous = controller.value;
      }
      expect(controller.value, lessThan(1));
      expect(controller.duration, Duration.zero);
      await settle(tester);
      expect(controller.value, 1);
      adapter.detach();
      controller.dispose();
    },
  );

  testWidgets(
    'interior endpoints finish exactly and reverse curves follow status',
    (tester) async {
      final adapter = SpringAdapter();
      late AnimationController controller;
      int completed = 0;
      await tester.pumpWidget(
        sample(
          adapter,
          onInit: (c) => controller = c,
          onComplete: (_) => completed++,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
      );
      adapter.target = .8;
      await settle(tester);
      expect(controller.value, .8);
      expect(controller.status, AnimationStatus.completed);
      expect(completed, 1);
      adapter.target = .2;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final opacity = tester
          .widget<FadeTransition>(find.byType(FadeTransition))
          .opacity
          .value;
      expect(
        opacity,
        closeTo(Curves.easeOut.transform(controller.value), 1e-9),
      );
      await settle(tester);
      expect(controller.value, .2);
      expect(controller.status, AnimationStatus.dismissed);
      expect(completed, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'first reverse from a settled interior mount selects reverse curve',
    (tester) async {
      final adapter = SpringAdapter(target: .8);
      late AnimationController controller;
      int completed = 0;
      await tester.pumpWidget(
        sample(
          adapter,
          onInit: (c) => controller = c,
          onComplete: (_) => completed++,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
      );
      adapter.target = .2;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(controller.status, AnimationStatus.reverse);
      final opacity = tester
          .widget<FadeTransition>(find.byType(FadeTransition))
          .opacity
          .value;
      expect(
        opacity,
        closeTo(Curves.easeOut.transform(controller.value), 1e-9),
      );
      expect(completed, 0);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('idle normalization tolerates a reentrant detach', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester);
    final adapter = SpringAdapter(target: .8);
    adapter.attach(controller);
    controller.addStatusListener((status) {
      if (status == AnimationStatus.dismissed) adapter.detach();
    });
    adapter.target = .2;
    await tester.pump(const Duration(seconds: 1));
    expect(controller.value, .8);
    expect(controller.isAnimating, isFalse);
    expect(tester.binding.transientCallbackCount, 0);
    controller.dispose();
  });

  testWidgets('same target and invalid target preserve an in-flight run', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester);
    final adapter = SpringAdapter();
    adapter.attach(controller);
    adapter.target = 1;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    final elapsed = controller.lastElapsedDuration,
        velocity = controller.velocity;
    adapter.target = 1;
    expect(() => adapter.target = double.nan, throwsArgumentError);
    expect(adapter.target, 1);
    expect(controller.lastElapsedDuration, elapsed);
    expect(controller.velocity, velocity);
    adapter.detach();
    controller.dispose();
  });

  testWidgets(
    'single attachment and bounds are checked without disturbing first owner',
    (tester) async {
      final first = AnimationController(vsync: tester),
          second = AnimationController(vsync: tester);
      final limited = AnimationController(vsync: tester, upperBound: .5);
      final adapter = SpringAdapter();
      expect(() => adapter.attach(limited), throwsArgumentError);
      adapter.attach(first);
      expect(() => adapter.attach(second), throwsStateError);
      adapter.updateValue(.7);
      expect(first.isAnimating, isTrue);
      expect(second.isAnimating, isFalse);
      adapter.detach();
      adapter.target = .3;
      adapter.attach(second);
      expect(second.value, .3);
      expect(second.isAnimating, isFalse);
      adapter.detach();
      first.dispose();
      second.dispose();
      limited.dispose();
    },
  );

  testWidgets(
    'detach cancels pending initial start and leaves external controller usable',
    (tester) async {
      final controller = AnimationController(
        vsync: tester,
        duration: const Duration(seconds: 1),
      );
      final adapter = SpringAdapter(target: 1, initialValue: 0);
      adapter.attach(controller);
      adapter.detach();
      await tester.pump(const Duration(seconds: 1));
      expect(controller.isAnimating, isFalse);
      expect(tester.binding.transientCallbackCount, 0);
      controller.forward();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(controller.value, greaterThan(0));
      controller.dispose();
    },
  );

  testWidgets(
    'unmount cancels active spring and hot reload reattaches safely',
    (tester) async {
      final adapter = SpringAdapter(target: 1, initialValue: 0);
      late AnimationController controller;
      await tester.pumpWidget(sample(adapter, onInit: (c) => controller = c));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(controller.isAnimating, isTrue);
      tester.binding.buildOwner!.reassemble(tester.binding.rootElement!);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(controller.isAnimating, isTrue);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets('reentrant detach while attaching leaves no timer or ticker', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester);
    final adapter = SpringAdapter(target: 1, initialValue: .2);
    controller.addListener(adapter.detach);
    adapter.attach(controller);
    await tester.pump(const Duration(seconds: 1));
    expect(controller.isAnimating, isFalse);
    expect(tester.binding.transientCallbackCount, 0);
    controller.removeListener(adapter.detach);
    controller.dispose();
  });

  testWidgets('reentrant detach on starting status stops the spring', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester);
    final adapter = SpringAdapter();
    adapter.attach(controller);
    controller.addStatusListener((status) {
      if (status == AnimationStatus.forward) adapter.detach();
    });
    adapter.target = 1;
    await tester.pump(const Duration(seconds: 1));
    expect(controller.isAnimating, isFalse);
    expect(tester.binding.transientCallbackCount, 0);
    controller.dispose();
  });

  testWidgets(
    'terminal callback can detach and take over external controller',
    (tester) async {
      final controller = AnimationController(
        vsync: tester,
        duration: const Duration(seconds: 10),
      );
      final adapter = SpringAdapter();
      adapter.attach(controller);
      var handedOff = false;
      controller.addStatusListener((status) {
        if (status == AnimationStatus.completed && !handedOff) {
          handedOff = true;
          controller.reverse();
          adapter.detach();
        }
      });
      adapter.target = 1;
      await tester.pump();
      for (var i = 0; i < 150 && !handedOff; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(handedOff, isTrue);
      expect(controller.isAnimating, isTrue);
      expect(controller.status, AnimationStatus.reverse);
      controller.dispose();
    },
  );

  testWidgets('reentrant target replacement keeps the newest run', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester);
    final adapter = SpringAdapter();
    adapter.attach(controller);
    var retargeted = false;
    controller.addStatusListener((status) {
      if (status == AnimationStatus.forward && !retargeted) {
        retargeted = true;
        adapter.target = .6;
      }
    });
    adapter.target = 1;
    await settle(tester);
    expect(controller.value, .6);
    expect(adapter.target, .6);
    adapter.detach();
    controller.dispose();
  });

  for (final behavior in AnimationBehavior.values) {
    testWidgets('reduced motion respects $behavior', (tester) async {
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final controller = AnimationController(
        vsync: tester,
        animationBehavior: behavior,
      );
      final adapter = SpringAdapter();
      adapter.attach(controller);
      adapter.target = .8;
      if (behavior == AnimationBehavior.normal) {
        expect(controller.value, .8);
        expect(controller.isAnimating, isFalse);
        adapter.target = .2;
        expect(controller.value, .2);
        expect(controller.status, AnimationStatus.dismissed);
      } else {
        expect(controller.value, 0);
        expect(controller.isAnimating, isTrue);
        await settle(tester);
        expect(controller.value, .8);
      }
      adapter.detach();
      controller.dispose();
    });
  }
}
