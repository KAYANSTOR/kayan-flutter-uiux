import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'pre-rendered zero duration keeps deferred callbacks and control',
    (tester) async {
      final events = <String>[];
      final samples = <double>[];
      late AnimationController controller;
      double? firstOpacity;
      double? firstControllerValue;
      await tester.pumpWidget(
        Animate(
              preRenderZeroDuration: true,
              onInit: (c) {
                controller = c;
                events.add('init');
              },
              onPlay: (_) => events.add('play'),
              onComplete: (_) => events.add('complete'),
              child: Builder(
                builder: (context) {
                  firstOpacity ??= context
                      .findAncestorWidgetOfExactType<FadeTransition>()!
                      .opacity
                      .value;
                  firstControllerValue ??= controller.value;
                  events.add('build');
                  return const SizedBox();
                },
              ),
            )
            .fadeOut(duration: Duration.zero)
            .callback(
              duration: Duration.zero,
              callback: (reverse) => events.add('effect:$reverse'),
            )
            .listen(duration: Duration.zero, callback: samples.add),
      );
      expect(firstOpacity, 0);
      expect(firstControllerValue, 0);
      await tester.pump(1.ms);
      expect(events.take(2), ['init', 'build']);
      expect(events.where((e) => e == 'effect:false'), hasLength(1));
      expect(events.where((e) => e == 'play'), hasLength(1));
      expect(events.where((e) => e == 'complete'), hasLength(1));
      expect(events.indexOf('play'), lessThan(events.indexOf('complete')));
      expect(samples, [1]);
      controller.value = 0;
      await tester.pump();
      expect(
        tester
            .widget<FadeTransition>(find.byType(FadeTransition))
            .opacity
            .value,
        1,
      );
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    },
  );

  for (final kind in [
    'delay',
    'paused',
    'value',
    'target',
    'adapter',
    'external',
    'nonzero',
    'init-stop',
    'init-value',
  ]) {
    testWidgets('pre-render preserves explicit $kind state', (tester) async {
      final external = AnimationController(vsync: const TestVSync());
      double? firstOpacity;
      final animate = Animate(
        preRenderZeroDuration: true,
        delay: kind == 'delay' ? 50.ms : null,
        autoPlay: kind != 'paused',
        value: kind == 'value' ? .4 : null,
        target: kind == 'target' ? 1 : null,
        adapter: kind == 'adapter' ? ValueAdapter(.25) : null,
        controller: kind == 'external' ? external : null,
        onInit: kind == 'init-stop'
            ? (_) => false
            : kind == 'init-value'
            ? (c) {
                c.value = .3;
              }
            : null,
        child: Builder(
          builder: (context) {
            firstOpacity ??= context
                .findAncestorWidgetOfExactType<FadeTransition>()!
                .opacity
                .value;
            return const SizedBox();
          },
        ),
      ).fadeOut(duration: kind == 'nonzero' ? 100.ms : Duration.zero);
      await tester.pumpWidget(animate);
      expect(
        firstOpacity,
        closeTo(switch (kind) {
          'value' => .6,
          'adapter' => .75,
          'init-value' => .7,
          _ => 1.0,
        }, .000001),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(100.ms);
      external.dispose();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('init true enables pre-render despite disabled autoPlay', (
    tester,
  ) async {
    double? first;
    await tester.pumpWidget(
      Animate(
        preRenderZeroDuration: true,
        autoPlay: false,
        onInit: (_) => true,
        child: Builder(
          builder: (context) {
            first ??= context
                .findAncestorWidgetOfExactType<FadeTransition>()!
                .opacity
                .value;
            return const SizedBox();
          },
        ),
      ).fadeOut(duration: Duration.zero),
    );
    expect(first, 0);
    await tester.pump(1.ms);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'AnimateList keeps stagger delays while pre-rendering first entry',
    (tester) async {
      final opacities = <double>[];
      final children = List.generate(
        2,
        (_) => Builder(
          builder: (context) {
            opacities.add(
              context
                  .findAncestorWidgetOfExactType<FadeTransition>()!
                  .opacity
                  .value,
            );
            return const SizedBox();
          },
        ),
      );
      await tester.pumpWidget(
        Column(
          children: children
              .animate(preRenderZeroDuration: true, interval: 50.ms)
              .fadeOut(duration: Duration.zero),
        ),
      );
      expect(opacities, [0, 1]);
      await tester.pump(50.ms);
      await tester.pump();
      expect(
        tester
            .widgetList<FadeTransition>(find.byType(FadeTransition))
            .map((w) => w.opacity.value),
        [0, 0],
      );
    },
  );

  testWidgets('instant timeline callback fires once without pre-render too', (
    tester,
  ) async {
    final callbacks = <bool>[];
    late AnimationController controller;
    await tester.pumpWidget(
      const SizedBox()
          .animate(onInit: (c) => controller = c)
          .fade(duration: Duration.zero)
          .callback(duration: Duration.zero, callback: callbacks.add),
    );
    await tester.pump(1.ms);
    expect(callbacks, [false]);
    controller.value = 0;
    callbacks.clear();
    controller.value = 1;
    await tester.pump();
    expect(
      callbacks,
      isEmpty,
      reason: 'Manual assignment retains its original interval boundary.',
    );
    controller.forward(from: 0);
    await tester.pump();
    expect(callbacks.where((reverse) => !reverse), hasLength(1));
  });

  testWidgets('pre-render is stable across curves and immediate removal', (
    tester,
  ) async {
    await tester.pumpWidget(
      const SizedBox()
          .animate(preRenderZeroDuration: true)
          .fadeOut(
            duration: Duration.zero,
            curve: Curves.easeIn,
            reverseCurve: Curves.easeOut,
          )
          .scaleXY(begin: 1, end: 2),
    );
    expect(
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value,
      0,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(1.ms);
    expect(tester.takeException(), isNull);
    expect(tester.binding.transientCallbackCount, 0);
  });
}
