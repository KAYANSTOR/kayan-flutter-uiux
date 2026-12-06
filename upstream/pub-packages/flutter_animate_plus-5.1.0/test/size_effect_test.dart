import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

class _NegativeCurve extends Curve {
  const _NegativeCurve();
  @override
  double transformInternal(double t) => -0.5;
}

void main() {
  testWidgets('pixel width changes layout and preserves natural height', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester, value: .5);
    const key = ValueKey('child');
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: const SizedBox(key: key, width: 40, height: 30)
              .animate(controller: controller, autoPlay: false)
              .width(begin: 40, end: 200, duration: const Duration(seconds: 1)),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(key)), const Size(120, 30));
    controller.value = 1;
    await tester.pump();
    expect(tester.getSize(find.byKey(key)), const Size(200, 30));
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('fractional size follows available parent bounds', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester, value: .5);
    const key = ValueKey('child');
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 200,
            height: 100,
            child: const SizedBox(key: key)
                .animate(controller: controller, autoPlay: false)
                .sizePct(begin: Offset.zero, end: const Offset(1, 1)),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(key)), const Size(100, 50));
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('negative curve overshoot never yields negative constraints', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: const SizedBox(key: ValueKey('child'))
              .animate(autoPlay: false, value: .5)
              .size(end: const Offset(100, 80), curve: const _NegativeCurve()),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const ValueKey('child'))), Size.zero);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'height leaves width intrinsic and fractional width can overflow',
    (tester) async {
      const key = ValueKey('child');
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: const SizedBox(
              key: key,
              width: 30,
              height: 20,
            ).animate(autoPlay: false, value: 1).height(end: 90),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(key)), const Size(30, 90));
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 200,
              height: 100,
              child: const SizedBox(
                key: key,
              ).animate(autoPlay: false, value: 1).widthPct(end: 1.5),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(key)), const Size(300, 100));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('size endpoints reject negative and nonfinite dimensions', (
    tester,
  ) async {
    for (final end in [
      const Offset(-1, 10),
      const Offset(double.infinity, 10),
      const Offset(double.nan, 1),
    ]) {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: const SizedBox().animate(autoPlay: false).size(end: end),
        ),
      );
      expect(tester.takeException(), isArgumentError);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('pixel size updates the tappable layout during playback', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester);
    var taps = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child:
              GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => taps++,
                    child: const SizedBox(width: 40, height: 40),
                  )
                  .animate(controller: controller, autoPlay: false)
                  .width(begin: 40, end: 200),
        ),
      ),
    );
    final point =
        tester.getCenter(find.byType(GestureDetector)) + const Offset(80, 0);
    await tester.tapAt(point);
    expect(taps, 0);
    controller.value = 1;
    await tester.pump();
    await tester.tapAt(point);
    expect(taps, 1);
    controller.value = 0;
    await tester.pump();
    await tester.tapAt(point);
    expect(taps, 1);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('fractional overflow follows parent hit-test boundaries', (
    tester,
  ) async {
    final controller = AnimationController(vsync: tester);
    var taps = 0;
    const parentKey = ValueKey('parent');
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            key: parentKey,
            width: 200,
            height: 100,
            child:
                GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => taps++,
                      child: const SizedBox(),
                    )
                    .animate(controller: controller, autoPlay: false)
                    .widthPct(begin: 0.5, end: 1.5),
          ),
        ),
      ),
    );
    final center = tester.getCenter(find.byKey(parentKey));
    await tester.tapAt(center + const Offset(75, 0));
    expect(taps, 0);
    controller.value = 1;
    await tester.pump();
    await tester.tapAt(center + const Offset(75, 0));
    expect(taps, 1);
    await tester.tapAt(center + const Offset(125, 0));
    expect(taps, 1);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('tight parent constraints win over an absolute endpoint', (
    tester,
  ) async {
    const childKey = ValueKey('child');
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 80,
            height: 40,
            child: const SizedBox(
              key: childKey,
            ).animate(autoPlay: false, value: 1).width(end: 200),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(childKey)), const Size(80, 40));
  });
}
