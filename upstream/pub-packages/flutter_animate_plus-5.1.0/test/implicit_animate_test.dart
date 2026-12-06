import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

const duration = Duration(milliseconds: 200);
const box = SizedBox(width: 100, height: 100);

Widget host(
  List<Effect> effects, {
  Key? animationKey,
  bool reduced = false,
  Duration? defaultDuration,
  Curve? defaultCurve,
  Duration? defaultDelay,
}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: AnimateDefaults(
      duration: defaultDuration,
      curve: defaultCurve,
      delay: defaultDelay,
      child: ImplicitAnimate(key: animationKey, effects: effects, child: box),
    ),
  ),
);

double fade(WidgetTester tester) =>
    tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value;
double scale(WidgetTester tester) =>
    tester.widget<Transform>(find.byType(Transform).last).transform.storage[0];
Offset slide(WidgetTester tester) =>
    tester.widget<SlideTransition>(find.byType(SlideTransition)).position.value;
Offset move(WidgetTester tester) {
  final matrix = tester
      .widget<Transform>(find.byType(Transform).last)
      .transform;
  return Offset(matrix.storage[12], matrix.storage[13]);
}

class CustomFade extends FadeEffect {
  const CustomFade();
}

void main() {
  testWidgets('targets use independent clocks and interrupt without jumps', (
    tester,
  ) async {
    List<Effect> effects(double opacity, double zoom) => [
      FadeEffect(begin: 1, end: opacity, duration: duration),
      ScaleEffect(begin: const Offset(1, 1), end: Offset(zoom, zoom)),
    ];
    await tester.pumpWidget(host(effects(0, 1)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(fade(tester), closeTo(.5, .001));
    await tester.pumpWidget(host(effects(0, 1.2)));
    expect(fade(tester), closeTo(.5, .001));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(fade(tester), closeTo(.25, .001));
    expect(scale(tester), closeTo(1.05, .001));
    await tester.pumpWidget(host(effects(1, 1.2)));
    expect(fade(tester), closeTo(.25, .001));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(fade(tester), closeTo(.625, .001));
    expect(scale(tester), closeTo(1.15, .001));
    await tester.pumpWidget(const SizedBox());
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('begin changes are ignored; a new key reapplies begin', (
    tester,
  ) async {
    await tester.pumpWidget(host([const FadeEffect(begin: 1, end: 1)]));
    await tester.pumpWidget(host([const FadeEffect(begin: 0, end: 1)]));
    expect(fade(tester), 1);
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pumpWidget(
      host([
        const FadeEffect(begin: 0, end: 1),
      ], animationKey: const ValueKey('new')),
    );
    expect(fade(tester), 0);
    await tester.pumpAndSettle();
    expect(fade(tester), 1);
  });

  testWidgets(
    'timing changes wait for the next endpoint, sampling the old curve',
    (tester) async {
      await tester.pumpWidget(
        host([
          const FadeEffect(
            begin: 0,
            end: 1,
            duration: duration,
            curve: Curves.easeIn,
          ),
        ]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final halfway = Curves.easeIn.transform(.5);
      expect(fade(tester), closeTo(halfway, .001));
      await tester.pumpWidget(
        host([
          const FadeEffect(begin: 1, end: 1, duration: Duration(seconds: 1)),
        ]),
      );
      expect(fade(tester), closeTo(halfway, .001));
      await tester.pump(const Duration(milliseconds: 50));
      final prior = Curves.easeIn.transform(.75);
      expect(fade(tester), closeTo(prior, .001));
      await tester.pumpWidget(
        host([const FadeEffect(end: 0, duration: Duration(milliseconds: 400))]),
      );
      expect(fade(tester), closeTo(prior, .001));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(fade(tester), closeTo(prior / 2, .001));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'scope and preceding effects resolve timing, scope changes keep active timing',
    (tester) async {
      List<Effect> effects(double end) => [
        FadeEffect(begin: 1, end: end),
        SlideEffect(begin: Offset.zero, end: Offset(end, 0)),
      ];
      await tester.pumpWidget(host(effects(0), defaultDuration: duration));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(fade(tester), closeTo(.5, .001));
      await tester.pumpWidget(
        host(effects(0), defaultDuration: const Duration(seconds: 1)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(fade(tester), 0);
      await tester.pumpWidget(
        host(effects(1), defaultDuration: const Duration(seconds: 1)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(fade(tester), closeTo(.5, .001));
      expect(slide(tester).dx, closeTo(.5, .001));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'retarget during delay replaces destination and restarts the wait',
    (tester) async {
      Widget delayed(double end) => host([
        FadeEffect(begin: 1, end: end, delay: duration, duration: duration),
      ]);
      await tester.pumpWidget(delayed(0));
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(delayed(.5));
      await tester.pump(const Duration(milliseconds: 150));
      expect(fade(tester), 1);
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(fade(tester), closeTo(.75, .001));
      await tester.pumpWidget(delayed(0));
      expect(fade(tester), closeTo(.75, .001));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'zero duration settles after its delay without persistent ticking',
    (tester) async {
      await tester.pumpWidget(
        host([
          const FadeEffect(
            begin: 0,
            end: 1,
            duration: Duration.zero,
            delay: duration,
          ),
        ]),
      );
      expect(fade(tester), 0);
      await tester.pump(duration);
      expect(fade(tester), 1);
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets(
    'reduced motion cancels motion and delays without replay on reenable',
    (tester) async {
      final effects = [const FadeEffect(begin: 0, end: 1, duration: duration)];
      await tester.pumpWidget(host(effects, reduced: true));
      expect(fade(tester), 1);
      await tester.pumpWidget(host(effects));
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(
        host([const FadeEffect(end: 0, duration: duration)]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(fade(tester), closeTo(.75, .001));
      await tester.pumpWidget(
        host([const FadeEffect(end: 0, duration: duration)], reduced: true),
      );
      expect(fade(tester), 0);
      await tester.pumpWidget(
        host([const FadeEffect(end: 1, delay: duration)], reduced: true),
      );
      expect(fade(tester), 1);
      await tester.pumpWidget(
        host([const FadeEffect(end: 1, delay: duration)]),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(fade(tester), 1);
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets('Slide and Move interpolate their original units', (
    tester,
  ) async {
    await tester.pumpWidget(
      host([
        const SlideEffect(
          begin: Offset.zero,
          end: Offset(1, .5),
          duration: duration,
        ),
        const MoveEffect(begin: Offset.zero, end: Offset(20, -40)),
      ]),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(slide(tester), const Offset(.5, .25));
    expect(move(tester), const Offset(10, -20));
    await tester.pumpWidget(
      host([
        const SlideEffect(
          begin: Offset.zero,
          end: Offset(-1, 0),
          duration: duration,
        ),
        const MoveEffect(begin: Offset.zero, end: Offset(20, -40)),
      ]),
    );
    expect(slide(tester), const Offset(.5, .25));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(slide(tester), const Offset(-.25, .125));
    expect(move(tester), const Offset(20, -40));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'visual configuration changes immediately without restarting scale',
    (tester) async {
      await tester.pumpWidget(
        host([
          const ScaleEffect(
            begin: Offset(1, 1),
            end: Offset(2, 2),
            duration: duration,
          ),
        ]),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(
        host([
          const ScaleEffect(
            begin: Offset.zero,
            end: Offset(2, 2),
            duration: duration,
            alignment: Alignment.topLeft,
            filterQuality: FilterQuality.high,
            transformHitTests: false,
          ),
        ]),
      );
      final transform = tester.widget<Transform>(find.byType(Transform));
      expect(transform.alignment, Alignment.topLeft);
      expect(transform.filterQuality, FilterQuality.high);
      expect(transform.transformHitTests, false);
      expect(scale(tester), 1.5);
      await tester.pumpAndSettle();
      expect(scale(tester), 2);
    },
  );

  testWidgets('shape changes reset the whole chain and cancel removed delays', (
    tester,
  ) async {
    await tester.pumpWidget(
      host([
        const FadeEffect(begin: 0, end: 1, duration: duration),
        const SlideEffect(delay: Duration(seconds: 1)),
      ]),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(
      host([const FadeEffect(begin: 0, end: 1, duration: duration)]),
    );
    expect(fade(tester), 0);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('validates unsupported types, subclasses and invalid config', (
    tester,
  ) async {
    final invalid = <Effect>[
      const RotateEffect(),
      const CustomFade(),
      const FadeEffect(reverseCurve: Curves.easeIn),
      const FadeEffect(end: double.nan),
      const FadeEffect(end: 2),
      const MoveEffect(end: Offset(double.infinity, 0)),
      const FadeEffect(duration: Duration(milliseconds: -1)),
      const FadeEffect(delay: Duration(milliseconds: -1)),
    ];
    for (final effect in invalid) {
      await tester.pumpWidget(
        host([const FadeEffect(), effect], animationKey: UniqueKey()),
      );
      expect(tester.takeException(), isArgumentError);
      await tester.pumpWidget(const SizedBox());
      expect(tester.binding.transientCallbackCount, 0);
    }
  });

  testWidgets('shared immutable effects do not share progress', (tester) async {
    const effect = FadeEffect(begin: 0, end: 1, duration: duration);
    Widget pair(bool second) => Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          box.animateImplicitly(key: const ValueKey('a'), effects: [effect]),
          if (second)
            box.animateImplicitly(key: const ValueKey('b'), effects: [effect]),
        ],
      ),
    );
    await tester.pumpWidget(pair(false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(pair(true));
    final fades = tester
        .widgetList<FadeTransition>(find.byType(FadeTransition))
        .toList();
    expect(fades[0].opacity.value, .5);
    expect(fades[1].opacity.value, 0);
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
  });
  testWidgets('invalid replacement leaves the previous animation untouched', (
    tester,
  ) async {
    await tester.pumpWidget(
      host([const FadeEffect(begin: 0, end: 1, duration: duration)]),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final active = tester
        .widget<FadeTransition>(find.byType(FadeTransition))
        .opacity;
    await tester.pumpWidget(
      host([
        const FadeEffect(begin: 1, end: 0, duration: duration),
        const RotateEffect(),
      ]),
    );
    expect(tester.takeException(), isArgumentError);
    expect(active.value, .5);
    await tester.pump(const Duration(milliseconds: 50));
    expect(active.value, closeTo(.75, .001));
    await tester.pumpWidget(
      host([const FadeEffect(begin: 0, end: 1, duration: duration)]),
    );
    await tester.pumpAndSettle();
  });

  testWidgets('keyed items preserve their independent progress on reorder', (
    tester,
  ) async {
    Widget items(List<String> order, String selected) => Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: order
            .map(
              (id) => box
                  .animateImplicitly(key: ValueKey(id))
                  .scaleXY(
                    begin: 1,
                    end: id == selected ? 2 : 1,
                    duration: duration,
                  ),
            )
            .toList(),
      ),
    );
    double value(String id) => tester
        .widget<Transform>(
          find.descendant(
            of: find.byKey(ValueKey(id)),
            matching: find.byType(Transform),
          ),
        )
        .transform
        .storage[0];
    await tester.pumpWidget(items(['a', 'b', 'c'], 'a'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(value('a'), 1.5);
    await tester.pumpWidget(items(['c', 'b', 'a'], 'b'));
    expect(value('a'), 1.5);
    expect(value('b'), 1);
    expect(value('c'), 1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(value('a'), 1.25);
    expect(value('b'), 1.5);
    expect(value('c'), 1);
    await tester.pumpAndSettle();
  });

  testWidgets('original move hit testing and fade semantics remain effective', (
    tester,
  ) async {
    var taps = 0;
    final semantics = tester.ensureSemantics();

    Widget target({required bool transformHitTests, required double opacity}) =>
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: ImplicitAnimate(
              effects: [
                MoveEffect(
                  begin: const Offset(20, 0),
                  end: const Offset(20, 0),
                  transformHitTests: transformHitTests,
                ),
                FadeEffect(
                  begin: opacity,
                  end: opacity,
                  duration: Duration.zero,
                ),
              ],
              child: Semantics(
                label: 'Moving target',
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => taps++,
                  child: box,
                ),
              ),
            ),
          ),
        );
    await tester.pumpWidget(target(transformHitTests: true, opacity: 1));
    final center = tester.getCenter(find.byType(ImplicitAnimate));
    await tester.tapAt(center + const Offset(20, 0));
    expect(taps, 1);
    expect(find.bySemanticsLabel('Moving target'), findsOneWidget);
    await tester.pumpWidget(target(transformHitTests: false, opacity: 1));
    await tester.tapAt(center - const Offset(40, 0));
    expect(taps, 2);
    await tester.pumpWidget(target(transformHitTests: false, opacity: 0));
    final labels = <String>[];
    void visit(SemanticsNode node) {
      labels.add(node.getSemanticsData().label);
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(
      tester
          .binding
          .renderViews
          .single
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    expect(labels, isNot(contains('Moving target')));
    await tester.pumpWidget(const SizedBox());
    expect(tester.binding.transientCallbackCount, 0);
    semantics.dispose();
  });

  testWidgets('inherited reverseCurve is rejected', (tester) async {
    await tester.pumpWidget(
      AnimateDefaults(
        reverseCurve: Curves.easeIn,
        child: host([const FadeEffect()]),
      ),
    );
    expect(tester.takeException(), isArgumentError);
    await tester.pumpWidget(const SizedBox());
  });
}
