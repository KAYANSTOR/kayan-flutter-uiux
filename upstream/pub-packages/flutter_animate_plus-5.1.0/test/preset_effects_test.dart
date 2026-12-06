import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every new preset is available in declarative and extension syntax', () {
    final pairs = <(Effect, Effect)>[
      (
        SlideInUpEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .slideInUp(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        SlideInDownEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .slideInDown(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        SlideInLeftEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .slideInLeft(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        SlideInRightEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .slideInRight(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        SlideOutUpEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .slideOutUp(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        SlideOutDownEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .slideOutDown(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        SlideOutLeftEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .slideOutLeft(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        SlideOutRightEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .slideOutRight(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FadeInUpEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .fadeInUp(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FadeInDownEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .fadeInDown(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FadeInLeftEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .fadeInLeft(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FadeInRightEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .fadeInRight(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FadeOutUpEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .fadeOutUp(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FadeOutDownEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .fadeOutDown(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FadeOutLeftEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .fadeOutLeft(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FadeOutRightEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .fadeOutRight(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FlipInXEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .flipInX(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FlipInYEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .flipInY(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FlipOutXEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .flipOutX(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        FlipOutYEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .flipOutY(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        ZoomInEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .zoomIn(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        ZoomOutEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .zoomOut(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        BounceInEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .bounceIn(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
      (
        BounceOutEffect(
          delay: 100.ms,
          duration: 200.ms,
          curve: Curves.easeIn,
          reverseCurve: Curves.easeOut,
        ),
        EffectList()
            .bounceOut(
              delay: 100.ms,
              duration: 200.ms,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .single,
      ),
    ];
    for (final (declarative, chained) in pairs) {
      expect(declarative.runtimeType, chained.runtimeType);
      expect(declarative.delay, chained.delay);
      expect(declarative.duration, chained.duration);
      expect(declarative.curve, chained.curve);
      expect(declarative.reverseCurve, chained.reverseCurve);
    }
  });

  test(
    'existing extension variations match declarative base-effect values',
    () {
      final pairs = <(Effect, Effect)>[
        (BlurXEffect(), EffectList().blurX().single),
        (BlurXEffect(begin: 2), EffectList().blurX(begin: 2).single),
        (BlurXEffect(end: 3), EffectList().blurX(end: 3).single),
        (BlurYEffect(), EffectList().blurY().single),
        (BlurYEffect(begin: 2), EffectList().blurY(begin: 2).single),
        (BlurYEffect(end: 3), EffectList().blurY(end: 3).single),
        (BlurXYEffect(), EffectList().blurXY().single),
        (BlurXYEffect(begin: 2), EffectList().blurXY(begin: 2).single),
        (BlurXYEffect(end: 3), EffectList().blurXY(end: 3).single),
        (ScaleXEffect(), EffectList().scaleX().single),
        (ScaleXEffect(begin: 2), EffectList().scaleX(begin: 2).single),
        (ScaleXEffect(end: 3), EffectList().scaleX(end: 3).single),
        (ScaleYEffect(), EffectList().scaleY().single),
        (ScaleYEffect(begin: 2), EffectList().scaleY(begin: 2).single),
        (ScaleYEffect(end: 3), EffectList().scaleY(end: 3).single),
        (ScaleXYEffect(), EffectList().scaleXY().single),
        (ScaleXYEffect(begin: 2), EffectList().scaleXY(begin: 2).single),
        (ScaleXYEffect(end: 3), EffectList().scaleXY(end: 3).single),
        (MoveXEffect(), EffectList().moveX().single),
        (MoveXEffect(begin: 2), EffectList().moveX(begin: 2).single),
        (MoveXEffect(end: 3), EffectList().moveX(end: 3).single),
        (MoveYEffect(), EffectList().moveY().single),
        (MoveYEffect(begin: 2), EffectList().moveY(begin: 2).single),
        (MoveYEffect(end: 3), EffectList().moveY(end: 3).single),
        (SlideXEffect(), EffectList().slideX().single),
        (SlideXEffect(begin: 2), EffectList().slideX(begin: 2).single),
        (SlideXEffect(end: 3), EffectList().slideX(end: 3).single),
        (SlideYEffect(), EffectList().slideY().single),
        (SlideYEffect(begin: 2), EffectList().slideY(begin: 2).single),
        (SlideYEffect(end: 3), EffectList().slideY(end: 3).single),
        (FadeInEffect(begin: .2), EffectList().fadeIn(begin: .2).single),
        (FadeOutEffect(begin: .8), EffectList().fadeOut(begin: .8).single),
        (
          ShakeXEffect(amount: 12, hz: 3),
          EffectList().shakeX(amount: 12, hz: 3).single,
        ),
        (
          ShakeYEffect(amount: 8, hz: 4),
          EffectList().shakeY(amount: 8, hz: 4).single,
        ),
        (FlipHEffect(begin: .2), EffectList().flipH(begin: .2).single),
        (FlipVEffect(end: .8), EffectList().flipV(end: .8).single),
        (DesaturateEffect(), EffectList().desaturate().single),
        (UntintEffect(), EffectList().untint().single),
        (ShowEffect(), EffectList().show().single),
        (HideEffect(), EffectList().hide().single),
        (
          WidthEffect(begin: 10, end: 80),
          EffectList().width(begin: 10, end: 80).single,
        ),
        (HeightEffect(end: 60), EffectList().height(end: 60).single),
        (
          SizePctEffect(end: Offset(1, 1)),
          EffectList().sizePct(end: Offset(1, 1)).single,
        ),
        (WidthPctEffect(end: .8), EffectList().widthPct(end: .8).single),
        (HeightPctEffect(end: .6), EffectList().heightPct(end: .6).single),
      ];
      for (final (declarative, chained) in pairs) {
        expect(
          declarative.begin,
          chained.begin,
          reason: '${declarative.runtimeType} begin',
        );
        expect(
          declarative.end,
          chained.end,
          reason: '${declarative.runtimeType} end',
        );
        if (declarative is ShakeEffect && chained is ShakeEffect) {
          expect(declarative.offset, chained.offset);
          expect(declarative.rotation, chained.rotation);
          expect(declarative.hz, chained.hz);
        }
        if (declarative is FlipEffect && chained is FlipEffect) {
          expect(declarative.direction, chained.direction);
        }
        if (declarative is SizeEffect && chained is SizeEffect) {
          expect(declarative.width, chained.width);
          expect(declarative.height, chained.height);
        }
      }
    },
  );

  test(
    'directional slide endpoints match their documented origins and exits',
    () {
      expect(SlideInUpEffect().begin, const Offset(0, 1));
      expect(SlideInDownEffect().begin, const Offset(0, -1));
      expect(SlideInLeftEffect().begin, const Offset(-1, 0));
      expect(SlideInRightEffect().begin, const Offset(1, 0));
      expect(SlideOutUpEffect().end, const Offset(0, -1));
      expect(SlideOutDownEffect().end, const Offset(0, 1));
      expect(SlideOutLeftEffect().end, const Offset(-1, 0));
      expect(SlideOutRightEffect().end, const Offset(1, 0));
    },
  );

  testWidgets('all named presets render their endpoints and midpoint', (
    tester,
  ) async {
    final effects = <Effect>[
      SlideInUpEffect(duration: 1.seconds),
      SlideInDownEffect(duration: 1.seconds),
      SlideInLeftEffect(duration: 1.seconds),
      SlideInRightEffect(duration: 1.seconds),
      SlideOutUpEffect(duration: 1.seconds),
      SlideOutDownEffect(duration: 1.seconds),
      SlideOutLeftEffect(duration: 1.seconds),
      SlideOutRightEffect(duration: 1.seconds),
      FadeInUpEffect(duration: 1.seconds),
      FadeInDownEffect(duration: 1.seconds),
      FadeInLeftEffect(duration: 1.seconds),
      FadeInRightEffect(duration: 1.seconds),
      FadeOutUpEffect(duration: 1.seconds),
      FadeOutDownEffect(duration: 1.seconds),
      FadeOutLeftEffect(duration: 1.seconds),
      FadeOutRightEffect(duration: 1.seconds),
      FlipInXEffect(duration: 1.seconds),
      FlipInYEffect(duration: 1.seconds),
      FlipOutXEffect(duration: 1.seconds),
      FlipOutYEffect(duration: 1.seconds),
      ZoomInEffect(duration: 1.seconds),
      ZoomOutEffect(duration: 1.seconds),
      BounceInEffect(duration: 1.seconds),
      BounceOutEffect(duration: 1.seconds),
    ];
    final controller = AnimationController(vsync: tester);
    for (final effect in effects) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Animate(
            controller: controller,
            autoPlay: false,
            effects: [effect],
            child: const SizedBox(width: 80, height: 80),
          ),
        ),
      );
      for (final value in [0.0, .5, 1.0]) {
        controller.value = value;
        await tester.pump();
        expect(
          tester.takeException(),
          isNull,
          reason: '${effect.runtimeType} at $value',
        );
      }
    }
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets(
    'fade-slide composition uses one inherited timeline before then',
    (tester) async {
      final controller = AnimationController(vsync: tester);
      final animation = const SizedBox(width: 80, height: 80)
          .animate(controller: controller, autoPlay: false)
          .effect(delay: 100.ms, duration: 200.ms)
          .fadeInUp()
          .then()
          .fadeOut(duration: 50.ms);
      expect(animation.duration, 350.ms);
      await tester.pumpWidget(animation);
      controller.value = 200 / 350;
      await tester.pump();
      final fades = tester
          .widgetList<FadeTransition>(find.byType(FadeTransition))
          .toList();
      expect(fades.map((fade) => fade.opacity.value), contains(.5));
      expect(
        tester
            .widget<SlideTransition>(find.byType(SlideTransition))
            .position
            .value,
        const Offset(0, .125),
      );
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );

  testWidgets('composed effects share reverseCurve without recreating logic', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester, value: 1);
    await tester.pumpWidget(
      const SizedBox(width: 80, height: 80)
          .animate(controller: controller, autoPlay: false)
          .fadeInUp(
            duration: 1.seconds,
            curve: Curves.easeInQuad,
            reverseCurve: Curves.easeOutQuad,
          ),
    );
    controller.reverse();
    await tester.pump();
    await tester.pump(250.ms);
    final progress = Curves.easeOutQuad.transform(.75);
    expect(
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value,
      closeTo(progress, .00001),
    );
    expect(
      tester
          .widget<SlideTransition>(find.byType(SlideTransition))
          .position
          .value
          .dy,
      closeTo(.25 * (1 - progress), .00001),
    );
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
}
