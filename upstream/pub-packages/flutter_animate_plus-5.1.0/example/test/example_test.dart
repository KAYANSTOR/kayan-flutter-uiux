import 'package:example/main.dart';
import 'package:example/examples/adapter_view.dart';
import 'package:example/examples/everything_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('navigation adapts and replay recreates the selected demo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MyApp(initialTab: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(NavigationBar), findsOneWidget);
    final first = tester.state(find.byType(AdapterView));
    await tester.tap(find.byTooltip('Replay animation'));
    await tester.pump();
    expect(tester.state(find.byType(AdapterView)), isNot(same(first)));
    tester.view.physicalSize = const Size(1024, 768);
    await tester.pump();
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    await tester.tap(find.text('Effects').last);
    await tester.pump();
    expect(find.byType(EverythingView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('adapter value survives a parent rebuild', (tester) async {
    late StateSetter rebuild;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return const Scaffold(body: AdapterView());
          },
        ),
      ),
    );
    await tester.pump();
    tester.widget<Slider>(find.byType(Slider)).onChanged!(0.7);
    await tester.pump(const Duration(milliseconds: 700));
    rebuild(() {});
    await tester.pump();
    expect(tester.widget<Slider>(find.byType(Slider)).value, 0.7);
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });

  testWidgets('catalog supports narrow constraints', (tester) async {
    tester.view.physicalSize = const Size(180, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: EverythingView())),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  for (final size in [
    const Size(320, 640),
    const Size(844, 390),
    const Size(768, 1024),
  ]) {
    testWidgets('all demos fit ${size.width} by ${size.height}', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (var tab = 0; tab < 5; tab++) {
        await tester.pumpWidget(MyApp(key: ValueKey(tab), initialTab: tab));
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull, reason: 'tab $tab');
      }
    });
  }
}
