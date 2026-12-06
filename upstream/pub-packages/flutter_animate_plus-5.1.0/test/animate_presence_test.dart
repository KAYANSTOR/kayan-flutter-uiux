import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

const step = Duration(milliseconds: 100);
const childKey = ValueKey('presence-child');
const content = SizedBox(key: childKey, width: 100, height: 100);

Widget host({
  required bool visible,
  Duration duration = const Duration(milliseconds: 200),
  Duration? reverseDuration,
  Duration enterDelay = Duration.zero,
  Duration exitDelay = Duration.zero,
  bool reduced = false,
  Widget child = content,
  AnimatePresenceBuilder? builder,
}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduced),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: AnimatePresence(
        visible: visible,
        duration: duration,
        reverseDuration: reverseDuration,
        enterDelay: enterDelay,
        exitDelay: exitDelay,
        builder: builder,
        child: child,
      ),
    ),
  ),
);

double opacity(WidgetTester tester) =>
    tester.widget<FadeTransition>(find.byType(FadeTransition)).opacity.value;

List<String> semanticsLabels(WidgetTester tester) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    labels.add(node.getSemanticsData().label);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return labels;
}

class TrackedChild extends StatefulWidget {
  const TrackedChild({super.key, required this.label, required this.events});
  final String label;
  final List<String> events;
  @override
  State<TrackedChild> createState() => _TrackedChildState();
}

class _TrackedChildState extends State<TrackedChild> {
  @override
  void initState() {
    super.initState();
    widget.events.add('mount ${widget.label}');
  }

  @override
  void dispose() {
    widget.events.add('dispose ${widget.label}');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(widget.label);
}

void main() {
  testWidgets('initially absent never mounts child and disposes without work', (
    tester,
  ) async {
    final events = <String>[];
    await tester.pumpWidget(
      host(
        visible: false,
        child: TrackedChild(label: 'A', events: events),
      ),
    );
    expect(events, isEmpty);
    expect(find.byType(FadeTransition), findsNothing);
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    expect(events, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'issue 136: wait 500ms then enter 300ms; exit immediately in 300ms',
    (tester) async {
      Widget scene(bool visible) => host(
        visible: visible,
        duration: const Duration(milliseconds: 300),
        enterDelay: const Duration(milliseconds: 500),
      );
      await tester.pumpWidget(scene(true));
      expect(opacity(tester), 0);
      expect(find.byKey(childKey), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pump(const Duration(milliseconds: 400));
      expect(opacity(tester), 0);
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pump(step);
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(opacity(tester), closeTo(.5, .001));
      await tester.pump(const Duration(milliseconds: 150));
      expect(opacity(tester), 1);
      await tester.pumpWidget(scene(false));
      expect(find.byKey(childKey), findsOneWidget);
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      expect(opacity(tester), closeTo(.5, .001));
      // Sample just beyond the end boundary to flush completion rounding.
      await tester.pump(const Duration(milliseconds: 151));
      expect(find.byKey(childKey), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets('cancel entrance wait while hidden, then start a fresh wait', (
    tester,
  ) async {
    Widget scene(bool visible) => host(
      visible: visible,
      enterDelay: step,
      exitDelay: const Duration(seconds: 1),
    );
    await tester.pumpWidget(scene(true));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(scene(false));
    expect(find.byKey(childKey), findsNothing);
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pumpWidget(scene(true));
    await tester.pump(const Duration(milliseconds: 50));
    expect(opacity(tester), 0);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(opacity(tester), 1);
  });

  testWidgets('exit wait holds progress; reentry cancels removal', (
    tester,
  ) async {
    Widget scene(bool visible) => host(visible: visible, exitDelay: step);
    await tester.pumpWidget(scene(true));
    await tester.pumpAndSettle();
    await tester.pumpWidget(scene(false));
    await tester.pump(const Duration(milliseconds: 50));
    expect(opacity(tester), 1);
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pumpWidget(scene(true));
    await tester.pump(const Duration(seconds: 1));
    expect(opacity(tester), 1);
    expect(find.byKey(childKey), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets(
    'interrupted directions continue without jumps and use proportional time',
    (tester) async {
      Widget scene(bool visible) => host(
        visible: visible,
        reverseDuration: const Duration(milliseconds: 400),
        exitDelay: step,
      );
      await tester.pumpWidget(scene(true));
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      await tester.pump(step);
      expect(opacity(tester), closeTo(.5, .001));
      await tester.pumpWidget(scene(false));
      expect(opacity(tester), closeTo(.5, .001));
      await tester.pump(step);
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      await tester.pump(step);
      expect(opacity(tester), closeTo(.25, .001));
      await tester.pumpWidget(scene(true));
      expect(opacity(tester), closeTo(.25, .001));
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      await tester.pump(step);
      expect(opacity(tester), closeTo(.75, .001));
      await tester.pump(const Duration(milliseconds: 51));
      expect(opacity(tester), 1);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(childKey), findsOneWidget);
    },
  );

  testWidgets(
    'retains last visible child and state despite hidden replacement',
    (tester) async {
      final events = <String>[];
      Widget scene(bool visible, String label) => host(
        visible: visible,
        child: TrackedChild(key: ValueKey(label), label: label, events: events),
      );
      await tester.pumpWidget(scene(true, 'A'));
      await tester.pumpAndSettle();
      final originalState = tester.state(find.byType(TrackedChild));
      await tester.pumpWidget(scene(false, 'B'));
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      await tester.pump(step);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('B'), findsNothing);
      expect(tester.state(find.byType(TrackedChild)), same(originalState));
      expect(events, ['mount A']);
      await tester.pumpWidget(scene(true, 'A'));
      expect(tester.state(find.byType(TrackedChild)), same(originalState));
      await tester.pumpAndSettle();
      await tester.pumpWidget(scene(false, 'B'));
      await tester.pumpAndSettle();
      expect(events, ['mount A', 'dispose A']);
      await tester.pumpWidget(scene(true, 'B'));
      expect(find.text('B'), findsOneWidget);
      expect(events, ['mount A', 'dispose A', 'mount B']);
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'different key on interrupted reentry replaces one child, not a switcher stack',
    (tester) async {
      final events = <String>[];
      Widget scene(bool visible, String label) => host(
        visible: visible,
        child: TrackedChild(key: ValueKey(label), label: label, events: events),
      );
      await tester.pumpWidget(scene(true, 'A'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(scene(false, 'B'));
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      await tester.pump(step);
      await tester.pumpWidget(scene(true, 'B'));
      expect(find.text('A'), findsNothing);
      expect(find.text('B'), findsOneWidget);
      expect(find.byType(TrackedChild), findsOneWidget);
      expect(events, containsAll(['dispose A', 'mount B']));
      expect(opacity(tester), closeTo(.5, .001));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'ignores pointer, focus and semantics at zero and as soon as exit requested',
    (tester) async {
      final handle = tester.ensureSemantics();
      final focus = FocusNode();
      var taps = 0;
      Widget scene(bool visible) => host(
        visible: visible,
        enterDelay: step,
        exitDelay: step,
        child: Focus(
          focusNode: focus,
          child: Semantics(
            label: 'Presence target',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: content,
            ),
          ),
        ),
      );
      await tester.pumpWidget(scene(true));
      await tester.tapAt(tester.getCenter(find.byKey(childKey)));
      expect(taps, 0);
      expect(focus.canRequestFocus, false);
      expect(semanticsLabels(tester), isNot(contains('Presence target')));
      await tester.pump(step);
      await tester.pumpAndSettle();
      await tester.tapAt(tester.getCenter(find.byKey(childKey)));
      expect(taps, 1);
      expect(focus.canRequestFocus, true);
      focus.requestFocus();
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      expect(focus.hasFocus, true);
      expect(semanticsLabels(tester), contains('Presence target'));
      await tester.pumpWidget(scene(false));
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      expect(opacity(tester), 1);
      expect(focus.canRequestFocus, false);
      expect(focus.hasFocus, false);
      expect(semanticsLabels(tester), isNot(contains('Presence target')));
      await tester.tapAt(tester.getCenter(find.byKey(childKey)));
      expect(taps, 1);
      await tester.pumpWidget(const SizedBox());
      focus.dispose();
      handle.dispose();
    },
  );

  testWidgets(
    'builder receives stable read-only progress and drives compound Animate effects',
    (tester) async {
      final animations = <Animation<double>>[];
      var builds = 0;
      Widget scene(bool visible) => host(
        visible: visible,
        builder: (context, animation, child) {
          animations.add(animation);
          builds++;
          return child
              .animate(adapter: AnimationAdapter(animation))
              .fade(duration: const Duration(milliseconds: 200))
              .scaleXY(begin: .8, end: 1)
              .moveY(begin: 20, end: 0);
        },
      );
      await tester.pumpWidget(scene(true));
      expect(animations.single, isNot(isA<AnimationController>()));
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      await tester.pump(step);
      expect(opacity(tester), closeTo(.5, .001));
      final transforms = tester
          .widgetList<Transform>(find.byType(Transform))
          .toList();
      expect(
        transforms.any((t) => (t.transform.storage[0] - .9).abs() < .001),
        true,
      );
      expect(
        transforms.any((t) => (t.transform.storage[13] - 10).abs() < .001),
        true,
      );
      expect(builds, 1);
      await tester.pumpWidget(scene(false));
      expect(animations.last, same(animations.first));
      expect(opacity(tester), closeTo(.5, .001));
      await tester.pumpAndSettle();
      expect(find.byKey(childKey), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets(
    'timing changes preserve pending and active timing until next visibility change',
    (tester) async {
      Widget scene(bool visible, Duration timing) => host(
        visible: visible,
        enterDelay: timing,
        exitDelay: timing,
        duration: timing,
      );
      await tester.pumpWidget(scene(true, step));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(scene(true, const Duration(milliseconds: 400)));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(opacity(tester), closeTo(.5, .001));
      await tester.pumpWidget(scene(true, const Duration(milliseconds: 400)));
      await tester.pump(const Duration(milliseconds: 50));
      expect(opacity(tester), 1);
      await tester.pumpWidget(scene(false, const Duration(milliseconds: 400)));
      await tester.pump(const Duration(milliseconds: 300));
      expect(opacity(tester), 1);
      await tester.pump(step);
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(opacity(tester), closeTo(.5, .001));
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'reduced motion settles initial, delayed and active requests without replay',
    (tester) async {
      Widget scene(bool visible, bool reduced) => host(
        visible: visible,
        reduced: reduced,
        enterDelay: step,
        exitDelay: step,
      );
      await tester.pumpWidget(scene(true, true));
      expect(opacity(tester), 1);
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(scene(false, true));
      expect(find.byKey(childKey), findsNothing);
      await tester.pumpWidget(scene(false, false));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(childKey), findsNothing);
      await tester.pumpWidget(scene(true, false));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(scene(true, true));
      expect(opacity(tester), 1);
      await tester.pumpWidget(scene(true, false));
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(scene(false, false));
      await tester.pump(step);
      await tester.pump(const Duration(microseconds: 1));
      await tester.pump();
      await tester.pump(step);
      expect(opacity(tester), closeTo(.5, .001));
      await tester.pumpWidget(scene(false, true));
      expect(find.byKey(childKey), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets(
    'zero durations obey delays and unmount immediately at exit completion',
    (tester) async {
      Widget scene(bool visible) => host(
        visible: visible,
        duration: Duration.zero,
        enterDelay: step,
        exitDelay: step,
      );
      await tester.pumpWidget(scene(true));
      expect(opacity(tester), 0);
      await tester.pump(step);
      expect(opacity(tester), 1);
      await tester.pumpWidget(scene(false));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byKey(childKey), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.byKey(childKey), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  for (final waiting in [true, false]) {
    testWidgets('disposal cancels ${waiting ? 'pending wait' : 'active run'}', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(visible: true, enterDelay: waiting ? step : Duration.zero),
      );
      if (!waiting) {
        await tester.pump(const Duration(microseconds: 1));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('duration defaults to 300ms independently from effect defaults', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: AnimateDefaults(
          duration: const Duration(seconds: 3),
          child: AnimatePresence(visible: true, child: content),
        ),
      ),
    );
    await tester.pump(const Duration(microseconds: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(opacity(tester), closeTo(.5, .001));
    await tester.pumpAndSettle();
  });

  testWidgets('negative timing is rejected before mounting a child', (
    tester,
  ) async {
    final events = <String>[];
    for (var i = 0; i < 4; i++) {
      const invalid = Duration(milliseconds: -1);
      await tester.pumpWidget(
        host(
          visible: true,
          duration: i == 0 ? invalid : step,
          reverseDuration: i == 1 ? invalid : null,
          enterDelay: i == 2 ? invalid : Duration.zero,
          exitDelay: i == 3 ? invalid : Duration.zero,
          child: TrackedChild(label: 'A', events: events),
        ),
      );
      expect(tester.takeException(), isArgumentError);
      await tester.pumpWidget(const SizedBox());
      expect(events, isEmpty);
      expect(tester.binding.transientCallbackCount, 0);
    }
  });
  testWidgets(
    'unmount during exit wait cancels removal work and releases child once',
    (tester) async {
      final events = <String>[];
      Widget scene(bool visible) => host(
        visible: visible,
        exitDelay: step,
        child: TrackedChild(label: 'A', events: events),
      );
      await tester.pumpWidget(scene(true));
      await tester.pumpAndSettle();
      await tester.pumpWidget(scene(false));
      await tester.pump(const Duration(milliseconds: 50));
      expect(events, ['mount A']);
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, false);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      expect(events, ['mount A', 'dispose A']);
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    },
  );
}
