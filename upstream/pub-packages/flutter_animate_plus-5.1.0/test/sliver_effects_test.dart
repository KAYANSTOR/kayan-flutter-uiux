import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

const _second = Duration(seconds: 1);

Widget _view(
  List<Widget> slivers, {
  Axis axis = Axis.vertical,
  bool reverse = false,
  TextDirection direction = TextDirection.ltr,
  ScrollController? scroll,
}) => Directionality(
  textDirection: direction,
  child: Center(
    child: SizedBox(
      width: 400,
      height: 400,
      child: CustomScrollView(
        scrollDirection: axis,
        reverse: reverse,
        controller: scroll,
        // Keep the constructor compatible with minimum Flutter 3.41.4.
        // ignore: deprecated_member_use
        cacheExtent: 0,
        slivers: slivers,
      ),
    ),
  ),
);

Widget _space(double extent) => SliverToBoxAdapter(
  child: SizedBox(width: extent, height: extent),
);

List<double> _geometry(RenderSliver sliver) {
  final g = sliver.geometry!;
  return [
    g.scrollExtent,
    g.layoutExtent,
    g.paintExtent,
    g.maxPaintExtent,
    // cacheExtent is the shared API with minimum Flutter 3.41.4.
    // ignore: deprecated_member_use
    g.cacheExtent,
    g.paintOrigin,
    g.hitTestExtent,
  ];
}

Offset _semanticOrigin(SemanticsNode node) {
  var point = node.rect.topLeft;
  SemanticsNode? current = node;
  while (current != null) {
    final transform = current.transform;
    if (transform != null) point = MatrixUtils.transformPoint(transform, point);
    current = current.parent;
  }
  return point;
}

List<String> _semanticsLabels(WidgetTester tester) {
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

class _TrackedController extends AnimationController {
  _TrackedController(TickerProvider vsync) : super(vsync: vsync);
  final values = <VoidCallback>{};
  final statuses = <AnimationStatusListener>{};
  @override
  void addListener(VoidCallback listener) {
    values.add(listener);
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    values.remove(listener);
    super.removeListener(listener);
  }

  @override
  void addStatusListener(AnimationStatusListener listener) {
    statuses.add(listener);
    super.addStatusListener(listener);
  }

  @override
  void removeStatusListener(AnimationStatusListener listener) {
    statuses.remove(listener);
    super.removeStatusListener(listener);
  }
}

void main() {
  for (final grid in [false, true]) {
    testWidgets(
      '${grid ? 'grid' : 'list'} keeps geometry and next section fixed',
      (tester) async {
        final controller = AnimationController(vsync: tester);
        final scroll = ScrollController();
        const sliverKey = ValueKey('layout');
        const nextKey = ValueKey('next');
        Widget content() => grid
            ? SliverGrid(
                key: sliverKey,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 80,
                ),
                delegate: SliverChildListDelegate.fixed(
                  List.generate(4, (_) => const SizedBox(height: 80)),
                ),
              )
            : SliverList(
                key: sliverKey,
                delegate: SliverChildListDelegate.fixed(
                  List.generate(2, (_) => const SizedBox(height: 80)),
                ),
              );
        Widget build(bool animate) => _view([
          animate
              ? content()
                    .animate(controller: controller, autoPlay: false)
                    .sliverMove(begin: const Offset(60, 30), duration: _second)
                    .sliverFade()
              : content(),
          const SliverToBoxAdapter(child: SizedBox(key: nextKey, height: 80)),
          _space(600),
        ], scroll: scroll);
        await tester.pumpWidget(build(false));
        final baseline = _geometry(tester.renderObject(find.byKey(sliverKey)));
        final nextPosition = tester.getTopLeft(find.byKey(nextKey));
        final extent = scroll.position.maxScrollExtent;
        await tester.pumpWidget(build(true));
        for (final value in [0.0, .5, 1.0]) {
          controller.value = value;
          await tester.pump();
          final child = tester.renderObject<RenderSliver>(
            find.byKey(sliverKey),
          );
          expect(_geometry(child), baseline);
          RenderObject current = child;
          while (current.parent is RenderSliver) {
            current = current.parent!;
            expect(_geometry(current as RenderSliver), baseline);
          }
          expect(tester.getTopLeft(find.byKey(nextKey)), nextPosition);
          expect(scroll.position.maxScrollExtent, extent);
        }
        await tester.pumpWidget(const SizedBox());
        controller.dispose();
        scroll.dispose();
      },
    );
  }

  testWidgets('AnimateList staggers a list and grid with move and fade', (
    tester,
  ) async {
    const keys = [ValueKey('first'), ValueKey('second')];
    final slivers = <Widget>[
      SliverList(
        delegate: SliverChildListDelegate.fixed([
          const SizedBox(key: ValueKey('first'), height: 80),
        ]),
      ),
      SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 1,
          mainAxisExtent: 80,
        ),
        delegate: SliverChildListDelegate.fixed([
          const SizedBox(key: ValueKey('second')),
        ]),
      ),
    ];
    await tester.pumpWidget(_view(slivers));
    final positions = keys
        .map((k) => tester.getTopLeft(find.byKey(k)))
        .toList();
    await tester.pumpWidget(
      _view(
        slivers
            .animate(interval: const Duration(milliseconds: 100))
            .sliverMove(begin: const Offset(100, 0), duration: _second)
            .sliverFade(duration: _second),
      ),
    );
    // Advance the fake timer clock and establish the zero-delay ticker first.
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 99));
    await tester.pump(const Duration(milliseconds: 100));
    final fades = keys
        .map(
          (key) => tester.widget<SliverFadeTransition>(
            find.ancestor(
              of: find.byKey(key),
              matching: find.byType(SliverFadeTransition),
            ),
          ),
        )
        .toList();
    expect(fades.map((fade) => fade.opacity.value).toList(), [
      closeTo(.199, 1e-6),
      closeTo(.1, 1e-6),
    ]);
    for (var i = 0; i < keys.length; i++) {
      expect(
        tester.getTopLeft(find.byKey(keys[i])) - positions[i],
        offsetMoreOrLessEquals(Offset(100 * (1 - fades[i].opacity.value), 0)),
      );
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  for (final axis in Axis.values) {
    for (final reverse in [false, true]) {
      for (final direction in TextDirection.values) {
        for (final transformHits in [false, true]) {
          testWidgets(
            'physical move and local pointer coordinates: $axis reverse=$reverse '
            '$direction transformHitTests=$transformHits',
            (tester) async {
              final semantics = tester.ensureSemantics();
              final controller = AnimationController(vsync: tester);
              const key = ValueKey('target');
              final events = <Offset>[];
              const delta = Offset(60, 35);
              await tester.pumpWidget(
                _view(
                  [
                    _space(100),
                    SliverToBoxAdapter(
                          child: SizedBox(
                            width: 100,
                            height: 100,
                            child: Center(
                              child: Semantics(
                                key: key,
                                container: true,
                                label: 'Moving target',
                                child: Listener(
                                  behavior: HitTestBehavior.opaque,
                                  onPointerDown: (event) =>
                                      events.add(event.localPosition),
                                  child: const SizedBox(width: 40, height: 40),
                                ),
                              ),
                            ),
                          ),
                        )
                        .animate(controller: controller, autoPlay: false)
                        .sliverMove(
                          begin: Offset.zero,
                          end: delta,
                          duration: _second,
                          transformHitTests: transformHits,
                        ),
                    _space(800),
                  ],
                  axis: axis,
                  reverse: reverse,
                  direction: direction,
                ),
              );
              final origin = tester.getTopLeft(find.byKey(key));
              final semanticOrigin = _semanticOrigin(
                tester.getSemantics(find.byKey(key)),
              );
              controller.value = 1;
              await tester.pump();
              expect(tester.getTopLeft(find.byKey(key)), origin + delta);
              expect(
                _semanticOrigin(tester.getSemantics(find.byKey(key))),
                semanticOrigin + delta * tester.view.devicePixelRatio,
              );
              await tester.tapAt(
                origin +
                    (transformHits ? delta : Offset.zero) +
                    const Offset(20, 20),
              );
              expect(events, [const Offset(20, 20)]);
              await tester.tapAt(
                origin +
                    (transformHits ? Offset.zero : delta) +
                    const Offset(20, 20),
              );
              expect(events, hasLength(1));
              await tester.pumpWidget(const SizedBox());
              controller.dispose();
              semantics.dispose();
            },
          );
        }
      }
    }
  }

  testWidgets(
    'translated hits can cross the original sliver extent inside viewport',
    (tester) async {
      var taps = 0;
      const targetKey = ValueKey('target');
      await tester.pumpWidget(
        _view([
          _space(80),
          SliverToBoxAdapter(
                child: Center(
                  child: GestureDetector(
                    onTap: () => taps++,
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox(
                      key: targetKey,
                      width: 40,
                      height: 40,
                    ),
                  ),
                ),
              )
              .animate(autoPlay: false, value: 1)
              .sliverMove(begin: Offset.zero, end: const Offset(0, 100)),
          _space(800),
        ]),
      );
      await tester.tapAt(tester.getCenter(find.byKey(targetKey)));
      expect(taps, 1);
    },
  );

  testWidgets(
    'viewport rejects translated content outside its bounds and restores after scroll',
    (tester) async {
      final scroll = ScrollController();
      final controller = AnimationController(vsync: tester);
      var taps = 0;
      const key = ValueKey('target');
      await tester.pumpWidget(
        _view([
          SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, index) => SizedBox(
                    height: 80,
                    child: index == 0
                        ? Center(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => taps++,
                              child: const SizedBox(
                                key: key,
                                width: 40,
                                height: 40,
                              ),
                            ),
                          )
                        : const SizedBox(),
                  ),
                  childCount: 30,
                ),
              )
              .animate(controller: controller, autoPlay: false)
              .sliverMove(begin: Offset.zero, end: const Offset(0, -100)),
        ], scroll: scroll),
      );
      final original = tester.getTopLeft(find.byKey(key));
      controller.value = 1;
      await tester.pump();
      await tester.tapAt(tester.getCenter(find.byKey(key)));
      expect(taps, 0);
      controller.value = .5;
      await tester.pump();
      scroll.jumpTo(1600);
      await tester.pump();
      expect(find.byKey(key), findsNothing);
      scroll.jumpTo(0);
      await tester.pump();
      expect(
        tester.getTopLeft(find.byKey(key)),
        original + const Offset(0, -50),
      );
      controller.value = 0;
      await tester.pump();
      await tester.tapAt(tester.getCenter(find.byKey(key)));
      expect(taps, 1);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      scroll.dispose();
    },
  );

  testWidgets(
    'reverse growth before the viewport center keeps physical pointer offsets',
    (tester) async {
      final controller = AnimationController(vsync: tester);
      const centerKey = ValueKey('center');
      const targetKey = ValueKey('reverse-target');
      const sliverKey = ValueKey('reverse-sliver');
      final events = <Offset>[];
      const delta = Offset(60, 20);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 400,
              height: 400,
              child: CustomScrollView(
                center: centerKey,
                anchor: .5,
                slivers: [
                  SliverToBoxAdapter(
                        key: sliverKey,
                        child: SizedBox(
                          height: 80,
                          child: Center(
                            child: Listener(
                              behavior: HitTestBehavior.opaque,
                              onPointerDown: (event) =>
                                  events.add(event.localPosition),
                              child: const SizedBox(
                                key: targetKey,
                                width: 40,
                                height: 40,
                              ),
                            ),
                          ),
                        ),
                      )
                      .animate(controller: controller, autoPlay: false)
                      .sliverMove(begin: Offset.zero, end: delta),
                  const SliverToBoxAdapter(
                    key: centerKey,
                    child: SizedBox(height: 800),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(
        tester
            .renderObject<RenderSliver>(find.byKey(sliverKey))
            .constraints
            .growthDirection,
        GrowthDirection.reverse,
      );
      final origin = tester.getTopLeft(find.byKey(targetKey));
      controller.value = 1;
      await tester.pump();
      expect(tester.getTopLeft(find.byKey(targetKey)), origin + delta);
      await tester.tapAt(origin + delta + const Offset(20, 20));
      expect(events, [const Offset(20, 20)]);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
    },
  );

  testWidgets(
    'paint is clipped at viewport even when its sliver has no scroll overflow',
    (tester) async {
      const boundaryKey = ValueKey('capture');
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: _view([
              const SliverToBoxAdapter(
                    child: ColoredBox(
                      color: Color(0xFFFF0000),
                      child: SizedBox(height: 80),
                    ),
                  )
                  .animate(autoPlay: false, value: 1)
                  .sliverMove(begin: Offset.zero, end: const Offset(0, -60)),
            ]),
          ),
        ),
      );
      final viewport = tester.getRect(find.byType(CustomScrollView));
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundaryKey),
      );
      final pixels = await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 1);
        final bytes = (await image.toByteData())!.buffer.asUint8List();
        List<int> pixel(double x, double y) {
          final start = (y.round() * image.width + x.round()) * 4;
          return bytes.sublist(start, start + 4);
        }

        final samples = [
          pixel(viewport.left + 10, viewport.top - 10),
          pixel(viewport.left + 10, viewport.top + 10),
        ];
        image.dispose();
        return samples;
      });
      expect(pixels, [
        [255, 255, 255, 255],
        [255, 0, 0, 255],
      ]);
    },
  );

  testWidgets(
    'fade at zero retains geometry and hit testing but hides semantics',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final controller = AnimationController(vsync: tester, value: 1);
      var taps = 0;
      const key = ValueKey('target');
      await tester.pumpWidget(
        _view([
          SliverToBoxAdapter(
                child: Semantics(
                  label: 'Fade target',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => taps++,
                    child: const SizedBox(key: key, height: 80),
                  ),
                ),
              )
              .animate(controller: controller, autoPlay: false)
              .sliverFade(duration: _second),
        ]),
      );
      expect(_semanticsLabels(tester), contains('Fade target'));
      final rect = tester.getRect(find.byKey(key));
      controller.value = 0;
      await tester.pump();
      expect(_semanticsLabels(tester), isNot(contains('Fade target')));
      expect(tester.getRect(find.byKey(key)), rect);
      await tester.tapAt(rect.center);
      expect(taps, 1);
      await tester.pumpWidget(const SizedBox());
      controller.dispose();
      semantics.dispose();
    },
  );

  testWidgets(
    'curves, interruption and controller replacement preserve lifecycle',
    (tester) async {
      final controller = _TrackedController(tester);
      final replacement = _TrackedController(tester);
      const key = ValueKey('child');
      Widget build(AnimationController control) => _view([
        const SliverToBoxAdapter(child: SizedBox(key: key, height: 80))
            .animate(controller: control, autoPlay: false)
            .sliverMove(
              begin: Offset.zero,
              end: const Offset(100, 0),
              duration: _second,
              curve: Curves.easeIn,
              reverseCurve: Curves.easeOut,
            )
            .sliverFade(),
      ]);
      await tester.pumpWidget(build(controller));
      final origin = tester.getTopLeft(find.byKey(key));
      final reference = CurvedAnimation(
        parent: controller,
        curve: Curves.easeIn,
        reverseCurve: Curves.easeOut,
      );
      void verify() {
        expect(
          tester.getTopLeft(find.byKey(key)).dx - origin.dx,
          closeTo(reference.value * 100, 1e-6),
        );
        expect(
          tester
              .widget<SliverFadeTransition>(find.byType(SliverFadeTransition))
              .opacity
              .value,
          closeTo(reference.value, 1e-6),
        );
      }

      controller.forward();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      verify();
      controller.reverse();
      await tester.pump(const Duration(milliseconds: 100));
      verify();
      await tester.pumpWidget(build(controller));
      verify();
      await tester.pump(const Duration(seconds: 1));
      controller.value = 1;
      controller.reverse();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      verify();
      controller.stop();
      reference.dispose();
      await tester.pumpWidget(build(replacement));
      expect(controller.values, isEmpty);
      expect(controller.statuses, isEmpty);
      replacement.forward();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const SizedBox());
      expect(replacement.values, isEmpty);
      expect(replacement.statuses, isEmpty);
      replacement.value = .7;
      expect(tester.takeException(), isNull);
      controller.dispose();
      replacement.dispose();
    },
  );
}
