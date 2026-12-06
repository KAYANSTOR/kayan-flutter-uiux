import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

class _Capture extends Effect<double> {
  const _Capture(this.capture, {super.duration, super.delay, super.curve});
  final void Function(EffectEntry) capture;
  @override
  Widget build(
    BuildContext context,
    Widget child,
    AnimationController controller,
    EffectEntry entry,
  ) {
    capture(entry);
    return child;
  }
}

class _ConstantChild extends StatelessWidget {
  const _ConstantChild();
  static int builds = 0;
  static int initializations = 0;
  static AnimationController? controller;
  @override
  Widget build(BuildContext context) {
    builds++;
    return const SizedBox()
        .animate(
          autoPlay: false,
          onInit: (value) {
            initializations++;
            controller = value;
          },
        )
        .fade();
  }
}

void main() {
  testWidgets(
    'nested defaults resolve explicit, previous and local precedence',
    (tester) async {
      final entries = <EffectEntry>[];
      final widget = Animate(
        autoPlay: false,
        effects: [
          _Capture(entries.add),
          _Capture(
            entries.add,
            duration: const Duration(milliseconds: 100),
            curve: Curves.linear,
          ),
          _Capture(entries.add),
        ],
      );
      final globalDuration = widget.duration;
      await tester.pumpWidget(
        AnimateDefaults(
          duration: const Duration(seconds: 2),
          delay: const Duration(milliseconds: 50),
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
          child: AnimateDefaults(
            duration: const Duration(seconds: 1),
            child: widget,
          ),
        ),
      );
      expect(entries.map((e) => e.duration), [
        const Duration(seconds: 1),
        const Duration(milliseconds: 100),
        const Duration(milliseconds: 100),
      ]);
      expect(
        entries.map((e) => e.delay),
        everyElement(const Duration(milliseconds: 50)),
      );
      expect(entries.map((e) => e.curve), [
        Curves.easeIn,
        Curves.linear,
        Curves.linear,
      ]);
      expect(entries.map((e) => e.reverseCurve), everyElement(Curves.easeOut));
      expect(widget.duration, globalDuration);
    },
  );

  testWidgets(
    'defaults update a const subtree without recreating its controller',
    (tester) async {
      _ConstantChild.builds = 0;
      _ConstantChild.initializations = 0;
      Widget build(Duration duration) =>
          AnimateDefaults(duration: duration, child: const _ConstantChild());
      await tester.pumpWidget(build(const Duration(seconds: 1)));
      final controller = _ConstantChild.controller!;
      expect(controller.duration, const Duration(seconds: 1));
      controller.value = 0.4;
      await tester.pumpWidget(build(const Duration(seconds: 2)));
      expect(_ConstantChild.controller, same(controller));
      expect(controller.duration, const Duration(seconds: 2));
      expect(controller.value, 0.4);
      expect(_ConstantChild.builds, 1);
      expect(_ConstantChild.initializations, 1);
    },
  );

  testWidgets('one Animate instance resolves independently in two scopes', (
    tester,
  ) async {
    final durations = <Duration?>[];
    final shared = const SizedBox()
        .animate(
          autoPlay: false,
          onInit: (controller) => durations.add(controller.duration),
        )
        .fade();
    await tester.pumpWidget(
      Column(
        children: [
          AnimateDefaults(duration: const Duration(seconds: 1), child: shared),
          AnimateDefaults(duration: const Duration(seconds: 2), child: shared),
        ],
      ),
    );
    expect(durations, [const Duration(seconds: 1), const Duration(seconds: 2)]);
    expect(shared.duration, Animate.defaultDuration);
  });

  testWidgets('default effect delay is not added twice after then', (
    tester,
  ) async {
    final entries = <EffectEntry>[];
    await tester.pumpWidget(
      AnimateDefaults(
        delay: const Duration(milliseconds: 100),
        duration: const Duration(milliseconds: 200),
        child: Animate(autoPlay: false)
            .addEffect(_Capture(entries.add))
            .then(delay: const Duration(milliseconds: 50))
            .addEffect(_Capture(entries.add))
            .addEffect(
              _Capture(entries.add, delay: const Duration(milliseconds: 20)),
            ),
      ),
    );
    expect(entries.map((e) => e.delay), [
      const Duration(milliseconds: 100),
      const Duration(milliseconds: 350),
      const Duration(milliseconds: 370),
    ]);
  });

  testWidgets(
    'onInit sees scoped duration and defaults do not reset active progress',
    (tester) async {
      late AnimationController controller;
      var inits = 0;
      final child = const SizedBox()
          .animate(
            onInit: (value) {
              controller = value;
              inits++;
            },
          )
          .fade();
      await tester.pumpWidget(
        AnimateDefaults(duration: const Duration(seconds: 1), child: child),
      );
      expect(controller.duration, const Duration(seconds: 1));
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 400));
      final progress = controller.value;
      await tester.pumpWidget(
        AnimateDefaults(duration: const Duration(seconds: 2), child: child),
      );
      expect(controller.value, progress);
      expect(controller.isAnimating, isTrue);
      expect(inits, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('target and defaults updated together use new duration', (
    tester,
  ) async {
    late AnimationController controller;
    Widget build(Duration duration, double target) => AnimateDefaults(
      duration: duration,
      child: const SizedBox()
          .animate(target: target, onInit: (value) => controller = value)
          .fade(),
    );
    await tester.pumpWidget(build(const Duration(milliseconds: 100), 0));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpWidget(build(const Duration(seconds: 1), 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.value, closeTo(0.1, 0.01));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('rebuilt child with only defaults change preserves progress', (
    tester,
  ) async {
    late AnimationController controller;
    var inits = 0;
    Widget build(Duration duration) => AnimateDefaults(
      duration: duration,
      child: const SizedBox()
          .animate(
            onInit: (value) {
              controller = value;
              inits++;
            },
          )
          .fade(),
    );
    await tester.pumpWidget(build(const Duration(seconds: 1)));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 400));
    final before = controller.value;
    await tester.pumpWidget(build(const Duration(seconds: 2)));
    expect(controller.value, before);
    expect(controller.duration, const Duration(seconds: 2));
    expect(inits, 1);
    await tester.pumpWidget(const SizedBox());
  });
}
