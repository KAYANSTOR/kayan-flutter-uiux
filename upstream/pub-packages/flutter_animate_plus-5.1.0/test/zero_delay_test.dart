import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('zero delay callbacks run after the first build', (tester) async {
    final events = <String>[];
    await tester.pumpWidget(
      Animate(
        onInit: (_) => events.add('init'),
        onPlay: (_) => events.add('play'),
        onComplete: (_) => events.add('complete'),
        child: Builder(
          builder: (_) {
            events.add('build');
            return const SizedBox();
          },
        ),
      ).fadeOut(duration: Duration.zero),
    );
    await tester.pump(const Duration(milliseconds: 1));
    expect(events, ['init', 'build', 'play', 'complete']);
  });

  testWidgets('zero delay effects receive the initial playback event', (
    tester,
  ) async {
    final callbacks = <bool>[];
    await tester.pumpWidget(
      const SizedBox()
          .animate()
          .fade(duration: const Duration(milliseconds: 100))
          .callback(duration: Duration.zero, callback: callbacks.add),
    );
    await tester.pump(const Duration(milliseconds: 1));
    expect(callbacks, [false]);
  });

  testWidgets('zero duration fade retains the first frame before completion', (
    tester,
  ) async {
    double? firstFrameOpacity;
    await tester.pumpWidget(
      Animate(
        child: Builder(
          builder: (context) {
            firstFrameOpacity = context
                .findAncestorWidgetOfExactType<FadeTransition>()!
                .opacity
                .value;
            return const SizedBox();
          },
        ),
      ).fadeOut(duration: Duration.zero),
    );
    // Characterizes upstream #163. Starting playback synchronously removes this
    // frame but also moves callbacks into build and skips effect listeners.
    expect(firstFrameOpacity, 1);
    await tester.pump(const Duration(milliseconds: 1));
    expect(
      tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value,
      0,
    );
  });
}
