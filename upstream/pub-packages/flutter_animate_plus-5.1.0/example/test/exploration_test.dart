import 'package:example/main.dart';
import 'package:example/recipes/playback_recipes.dart';
import 'package:example/examples/everything_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pause holds controller time and resume excludes paused time', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp(initialTab: 4));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    final controller = tester
        .widget<Animate>(find.byType(Animate).first)
        .controller!;
    expect(controller.value, greaterThan(0));
    await tester.tap(find.byTooltip('Pause animation'));
    await tester.pump();
    final paused = controller.value;
    await tester.pump(const Duration(seconds: 5));
    expect(controller.value, paused);
    expect(controller.isAnimating, isFalse);
    await tester.tap(find.byTooltip('Resume animation'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(controller.value, closeTo(paused + .1, .02));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('background pause resumes without skipped progress', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp(initialTab: 4));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 180));
    final controller = tester
        .widget<Animate>(find.byType(Animate).first)
        .controller!;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    final held = controller.value;
    await tester.pump(const Duration(seconds: 5));
    expect(controller.value, held);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    expect(controller.value, closeTo(held + .1, .02));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('search, empty state, category and code copying work', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(const MyApp(initialTab: 3));
    await tester.enterText(find.byType(TextField), 'not-an-effect');
    await tester.pump();
    expect(find.textContaining('No matching effects'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilterChip, 'Layout'));
    await tester.pump();
    expect(find.text('width'), findsOneWidget);
    expect(find.text('2 effects · Open code to copy a chain'), findsOneWidget);
    await tester.tap(find.text('View code').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Copy code'));
    await tester.pump();
    expect(copied, contains('.width(begin: 40, end: 120)'));
    expect(find.text('Code copied'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('preset category preserves the catalog and exposes real chains', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp(initialTab: 3));
    expect(find.text('52 effects · Open code to copy a chain'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Presets'));
    await tester.pump();
    expect(find.text('4 effects · Open code to copy a chain'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'bounceIn');
    await tester.pump();
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Text && widget.data == 'bounceIn',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('View code'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.textContaining(
        '.effect(delay: 750.ms, duration: 1500.ms)\n  .bounceIn();',
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('overview opens playback recipes', (tester) async {
    await tester.pumpWidget(const MyApp());
    final link = find.widgetWithText(ListTile, 'Playback recipes');
    await tester.scrollUntilVisible(
      link,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(tester.element(link), alignment: .5);
    await tester.pump();
    await tester.tap(link);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(PlaybackRecipesPage), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('reduced motion shows visible static content until opt in', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: FlutterAnimateExample(initialTab: 4),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Hello, motion.'), findsOneWidget);
    expect(find.byType(Animate), findsNothing);
    await tester.tap(find.text('Enable demos'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(Animate), findsOneWidget);
    final controller = tester.widget<Animate>(find.byType(Animate)).controller!;
    expect(controller.value, greaterThan(0));
    expect(controller.value, lessThan(1));
    await tester.tap(find.text('Use static previews'));
    await tester.pump();
    expect(find.byType(Animate), findsNothing);
    expect(find.text('Hello, motion.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('overview shortcuts navigate to their demo', (tester) async {
    await tester.pumpWidget(const MyApp());
    final link = find.widgetWithText(ListTile, 'Effects');
    await tester.scrollUntilVisible(
      link,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await Scrollable.ensureVisible(tester.element(link), alignment: .5);
    await tester.pump();
    await tester.tap(link);
    await tester.pump();
    expect(find.byType(EverythingView), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('all sections support large text at phone width', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (var tab = 0; tab < 5; tab++) {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 640),
              textScaler: TextScaler.linear(2),
            ),
            child: FlutterAnimateExample(key: ValueKey(tab), initialTab: tab),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull, reason: 'tab $tab');
    }
    await tester.pumpWidget(const SizedBox());
  });
}
