import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

class _TrackingController extends AnimationController {
  _TrackingController() : super(vsync: const TestVSync());
  final Set<AnimationStatusListener> statusListeners = {};
  @override
  void addStatusListener(AnimationStatusListener listener) {
    statusListeners.add(listener);
    super.addStatusListener(listener);
  }

  @override
  void removeStatusListener(AnimationStatusListener listener) {
    statusListeners.remove(listener);
    super.removeStatusListener(listener);
  }
}

void main() {
  testWidgets('effect rebuilds do not accumulate controller status listeners', (
    tester,
  ) async {
    final controller = _TrackingController();
    for (var i = 0; i < 20; i++) {
      await tester.pumpWidget(
        const SizedBox()
            .animate(controller: controller, autoPlay: false)
            .fade(curve: Curves.easeIn)
            .scale(),
      );
      expect(controller.statusListeners.length, 1);
    }
    await tester.pumpWidget(const SizedBox());
    expect(controller.statusListeners, isEmpty);
    controller.dispose();
  });

  testWidgets('zero-duration effects have finite animation values', (
    tester,
  ) async {
    await tester.pumpWidget(
      const SizedBox().animate().fade(duration: Duration.zero),
    );
    await tester.pump(1.ms);
    await tester.pump(1.ms);
    expect(tester.takeException(), isNull);
    expect(
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value,
      1,
    );
  });
}
