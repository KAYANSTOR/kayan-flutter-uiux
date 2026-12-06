import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

const _duration = Duration(seconds: 1);

Future<void> _start(WidgetTester tester, Widget widget) async {
  await tester.pumpWidget(widget);
  await tester.pump(const Duration(milliseconds: 1));
  await tester.pump();
}

void main() {
  testWidgets('typed void onInit can return false to veto automatic playback', (
    tester,
  ) async {
    late AnimationController controller;
    var plays = 0;
    bool initialize(AnimationController c) {
      controller = c;
      return false;
    }

    final AnimateCallback callback = initialize;
    await _start(
      tester,
      const SizedBox()
          .animate(onInit: callback, onPlay: (_) => plays++)
          .fade(duration: _duration),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(controller.value, 0);
    expect(controller.isAnimating, isFalse);
    expect(plays, 0);
  });

  testWidgets('true overrides autoPlay false and respects the initial delay', (
    tester,
  ) async {
    late AnimationController controller;
    var plays = 0;
    await _start(
      tester,
      const SizedBox()
          .animate(
            autoPlay: false,
            delay: const Duration(milliseconds: 200),
            onInit: (c) {
              controller = c;
              return true;
            },
            onPlay: (_) => plays++,
          )
          .fade(duration: _duration),
    );
    await tester.pump(const Duration(milliseconds: 198));
    expect(plays, 0);
    expect(controller.isAnimating, isFalse);
    await tester.pump(const Duration(milliseconds: 1));
    expect(plays, 1);
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.value, greaterThan(0));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'void tear-off, incidental values and async results retain autoPlay',
    (tester) async {
      late AnimationController controller;
      void initialize(AnimationController c) {
        controller = c;
      }

      final callbacks = <AnimateInitCallback>[
        initialize,
        (c) {
          controller = c;
        },
        (c) {
          controller = c;
          return null;
        },
        (c) {
          controller = c;
          return 7;
        },
        (c) async {
          controller = c;
          return false;
        },
      ];
      for (final callback in callbacks) {
        for (final enabled in [false, true]) {
          await _start(
            tester,
            const SizedBox()
                .animate(key: UniqueKey(), autoPlay: enabled, onInit: callback)
                .fade(duration: _duration),
          );
          await tester.pump(const Duration(milliseconds: 100));
          expect(controller.isAnimating, enabled);
          expect(controller.value, enabled ? greaterThan(0) : 0);
          await tester.pumpWidget(const SizedBox());
        }
      }
    },
  );

  testWidgets(
    'explicit autoPlay updates replace the initial decision without another onInit',
    (tester) async {
      late AnimationController controller;
      var inits = 0;
      Widget build(bool enabled) => const SizedBox()
          .animate(
            autoPlay: enabled,
            onInit: (c) {
              controller = c;
              inits++;
              return false;
            },
          )
          .fade(duration: _duration);
      await _start(tester, build(true));
      expect(controller.isAnimating, isFalse);
      await tester.pumpWidget(build(false));
      await tester.pumpWidget(build(true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.isAnimating, isTrue);
      expect(controller.value, greaterThan(0));
      expect(inits, 1);
      await tester.pumpWidget(build(false));
      final held = controller.value;
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.value, held);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'decision survives rebuild, changed duration and hot reload on the same controller',
    (tester) async {
      late AnimationController controller;
      var inits = 0;
      Widget build(Duration duration) => const SizedBox()
          .animate(
            onInit: (c) {
              controller = c;
              inits++;
              return false;
            },
          )
          .fade(duration: duration);
      await _start(tester, build(_duration));
      final original = controller;
      await tester.pumpWidget(build(const Duration(seconds: 2)));
      tester.binding.buildOwner!.reassemble(
        tester.binding.rootElement!,
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller, same(original));
      expect(inits, 1);
      expect(controller.isAnimating, isFalse);
      expect(controller.value, 0);
    },
  );

  testWidgets('veto leaves manual playback and explicit target independent', (
    tester,
  ) async {
    late AnimationController controller;
    var plays = 0;
    await _start(
      tester,
      const SizedBox()
          .animate(
            onInit: (c) {
              controller = c;
              c.forward();
              return false;
            },
            onPlay: (_) => plays++,
          )
          .fade(duration: _duration),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(controller.value, greaterThan(0));
    expect(plays, 0);
    await tester.pumpWidget(const SizedBox());
    await _start(
      tester,
      const SizedBox()
          .animate(
            target: .6,
            onInit: (c) {
              controller = c;
              return false;
            },
            onPlay: (_) => plays++,
          )
          .fade(duration: _duration),
    );
    await tester.pump(_duration);
    expect(controller.value, .6);
    expect(plays, 0);
  });

  testWidgets('veto leaves adapters independent', (tester) async {
    final progress = ValueNotifier(.3);
    late AnimationController controller;
    await _start(
      tester,
      const SizedBox()
          .animate(
            adapter: ValueNotifierAdapter(progress),
            onInit: (c) {
              controller = c;
              return false;
            },
          )
          .fade(duration: _duration),
    );
    expect(controller.value, .3);
    progress.value = .8;
    await tester.pump();
    expect(controller.value, .8);
    await tester.pumpWidget(const SizedBox());
    progress.value = .2;
    expect(tester.takeException(), isNull);
    progress.dispose();
  });

  testWidgets(
    'controller replacement resets decisions and external controllers skip onInit',
    (tester) async {
      final external = AnimationController(vsync: tester);
      late AnimationController internal;
      var inits = 0;
      Widget build(AnimationController? controller) => const SizedBox()
          .animate(
            controller: controller,
            onInit: (c) {
              internal = c;
              inits++;
              return false;
            },
          )
          .fade(duration: _duration);
      await _start(tester, build(null));
      final first = internal;
      expect(first.isAnimating, isFalse);
      await tester.pumpWidget(build(external));
      await tester.pump(const Duration(milliseconds: 100));
      expect(external.isAnimating, isTrue);
      expect(inits, 1);
      await tester.pumpWidget(build(null));
      expect(internal, isNot(same(first)));
      expect(inits, 2);
      expect(internal.isAnimating, isFalse);
      await tester.pumpWidget(const SizedBox());
      external.dispose();
    },
  );

  testWidgets(
    'AnimateList decisions are independent and delayed disposal is safe',
    (tester) async {
      final controllers = <AnimationController>[];
      var inits = 0;
      var plays = 0;
      await _start(
        tester,
        Column(
          children: [const SizedBox(), const SizedBox()]
              .animate(
                interval: const Duration(milliseconds: 200),
                onInit: (c) {
                  controllers.add(c);
                  return inits++ != 0;
                },
                onPlay: (_) => plays++,
              )
              .fade(duration: _duration),
        ),
      );
      expect(controllers, hasLength(2));
      await tester.pump(const Duration(milliseconds: 100));
      expect(controllers.every((c) => !c.isAnimating), isTrue);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(_duration);
      expect(plays, 0);
      expect(tester.takeException(), isNull);
    },
  );
}
