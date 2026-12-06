import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _list(ScrollController scroll) => Directionality(
  textDirection: TextDirection.ltr,
  child: ListView.builder(
    controller: scroll,
    itemBuilder: (_, index) => const SizedBox(height: 100),
  ),
);

void main() {
  testWidgets('unbounded scroll preserves progress without a finite end', (
    tester,
  ) async {
    final scroll = ScrollController();
    final controller = AnimationController(vsync: tester, value: .4);
    await tester.pumpWidget(_list(scroll));
    expect(scroll.position.maxScrollExtent, double.infinity);
    final adapter = ScrollAdapter(scroll)..attach(controller);
    expect(controller.value, .4);
    scroll.jumpTo(200);
    expect(controller.value, .4);
    expect(controller.value.isFinite, isTrue);
    adapter.detach();
    await tester.pumpWidget(const SizedBox());
    scroll.dispose();
    controller.dispose();
  });

  testWidgets('unbounded scroll supports a finite explicit pixel range', (
    tester,
  ) async {
    final scroll = ScrollController();
    final controller = AnimationController(vsync: tester);
    await tester.pumpWidget(_list(scroll));
    expect(scroll.position.maxScrollExtent, double.infinity);
    final adapter = ScrollAdapter(scroll, begin: 100, end: 300)
      ..attach(controller);
    expect(controller.value, 0);
    scroll.jumpTo(200);
    expect(controller.value, .5);
    scroll.jumpTo(400);
    expect(controller.value, 1);
    adapter.detach();
    await tester.pumpWidget(const SizedBox());
    scroll.dispose();
    controller.dispose();
  });

  testWidgets('unbounded scroll cannot resolve end-relative offsets', (
    tester,
  ) async {
    final scroll = ScrollController();
    final controller = AnimationController(vsync: tester, value: .6);
    await tester.pumpWidget(_list(scroll));
    final adapter = ScrollAdapter(scroll, end: -100)..attach(controller);
    expect(controller.value, .6);
    scroll.jumpTo(200);
    expect(controller.value, .6);
    adapter.detach();
    await tester.pumpWidget(const SizedBox());
    scroll.dispose();
    controller.dispose();
  });
}
