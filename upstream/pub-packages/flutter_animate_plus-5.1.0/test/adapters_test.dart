import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('scroll begin zero uses start and clamps overscroll', (
    tester,
  ) async {
    final scroll = ScrollController();
    final animation = AnimationController(vsync: const TestVSync());
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ListView(
          controller: scroll,
          children: const [SizedBox(height: 2000)],
        ),
      ),
    );
    final adapter = ScrollAdapter(scroll, begin: 0, end: 100);
    adapter.attach(animation);
    expect(animation.value, 0);
    scroll.jumpTo(50);
    expect(animation.value, .5);
    scroll.jumpTo(-20);
    expect(animation.value, 0);
    scroll.jumpTo(150);
    expect(animation.value, 1);
    adapter.detach();
    await tester.pumpWidget(const SizedBox());
    scroll.dispose();
    animation.dispose();
  });

  testWidgets('equal scroll bounds produce a finite step', (tester) async {
    final scroll = ScrollController();
    final animation = AnimationController(vsync: const TestVSync());
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ListView(
          controller: scroll,
          children: const [SizedBox(height: 2000)],
        ),
      ),
    );
    final adapter = ScrollAdapter(scroll, begin: 100, end: 100);
    adapter.attach(animation);
    expect(animation.value, 0);
    scroll.jumpTo(100);
    expect(animation.value, 1);
    adapter.detach();
    await tester.pumpWidget(const SizedBox());
    scroll.dispose();
    animation.dispose();
  });

  testWidgets('animated adapters follow frame time and can reattach', (
    tester,
  ) async {
    final controller = AnimationController(
      vsync: const TestVSync(),
      duration: 1.seconds,
    );
    final notifier = ValueNotifier(0.0);
    final adapter = ValueNotifierAdapter(notifier, animated: true);
    adapter.attach(controller);
    notifier.value = 1;
    await tester.pump();
    await tester.pump(500.ms);
    expect(controller.value, closeTo(.5, .001));
    await tester.pump(500.ms);
    expect(controller.value, 1);
    adapter.detach();
    notifier.value = 0;
    expect(controller.value, 1);
    adapter.attach(controller);
    expect(controller.value, 0);
    notifier.value = 1;
    await tester.pump();
    await tester.pump(250.ms);
    expect(controller.value, closeTo(.25, .001));
    adapter.detach();
    await tester.pump(1.seconds);
    expect(tester.binding.transientCallbackCount, 0);
    notifier.dispose();
    controller.dispose();
  });

  testWidgets('animated zero-duration adapter reaches target immediately', (
    tester,
  ) async {
    final controller = AnimationController(
      vsync: const TestVSync(),
      duration: Duration.zero,
    );
    final adapter = ValueAdapter(0, animated: true)..attach(controller);
    adapter.value = 1;
    expect(controller.value, 1);
    expect(tester.binding.transientCallbackCount, 0);
    adapter.detach();
    controller.dispose();
  });
}
