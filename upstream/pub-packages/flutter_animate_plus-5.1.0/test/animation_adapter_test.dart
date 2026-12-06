import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('source progress, replacement, detach and ownership', (
    tester,
  ) async {
    final source = AnimationController(vsync: tester, value: 0.25);
    final next = AnimationController(vsync: tester, value: 0.75);
    Widget build(Animation<double> animation) =>
        const SizedBox().animate(adapter: AnimationAdapter(animation)).fadeIn();
    double opacity() => tester
        .widget<FadeTransition>(find.byType(FadeTransition))
        .opacity
        .value;
    await tester.pumpWidget(build(source));
    expect(opacity(), 0.25);
    source.value = 0.5;
    await tester.pump();
    expect(opacity(), 0.5);
    await tester.pumpWidget(build(next));
    source.value = 0;
    await tester.pump();
    expect(opacity(), 0.75);
    await tester.pumpWidget(const SizedBox());
    source.value = 1;
    next.value = 1;
    expect(tester.takeException(), isNull);
    source.dispose();
    next.dispose();
  });

  testWidgets('switcher retains outgoing children through rapid replacements', (
    tester,
  ) async {
    Widget build(String value) => Directionality(
      textDirection: TextDirection.ltr,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) =>
            child.animate(adapter: AnimationAdapter(animation)).fadeIn(),
        child: Text(value, key: ValueKey(value)),
      ),
    );
    await tester.pumpWidget(build('A'));
    await tester.pumpWidget(build('B'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(build('C'));
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('A'), findsNothing);
    expect(find.text('B'), findsNothing);
    expect(find.text('C'), findsOneWidget);
    final fade = tester.widget<FadeTransition>(find.byType(FadeTransition));
    expect(fade.opacity.value, 1);
  });

  testWidgets('clamps source overshoot and rejects non-finite progress', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester);
    final high = AnimationAdapter(const AlwaysStoppedAnimation(1.2));
    high.attach(controller);
    expect(controller.value, 1);
    high.detach();
    final invalid = AnimationAdapter(const AlwaysStoppedAnimation(double.nan));
    expect(() => invalid.attach(controller), throwsArgumentError);
    controller.dispose();
  });
}
