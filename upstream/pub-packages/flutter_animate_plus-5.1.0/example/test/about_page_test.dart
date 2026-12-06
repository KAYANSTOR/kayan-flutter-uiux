import 'package:example/about_page.dart';
import 'package:example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/link.dart';

const destinations = <String, String>{
  'Visit my portfolio': 'https://hensell.dev',
  'Support on Ko-fi': 'https://ko-fi.com/hensell',
  'Package on pub.dev': 'https://pub.dev/packages/flutter_animate_plus',
  'Source and issues': 'https://github.com/Hensell/flutter_animate_plus',
  'Original project by gskinner': 'https://github.com/gskinner/flutter_animate',
};

void main() {
  for (int tab = 0; tab < 5; tab++) {
    testWidgets('About is available from tab $tab and Back restores it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(MyApp(initialTab: tab));
      await tester.pump(const Duration(milliseconds: 1));
      await tester.tap(find.byTooltip('About Flutter Animate Plus'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(AboutPage), findsOneWidget);
      expect(find.text('Maintained by Hensell'), findsOneWidget);
      expect(FlutterAnimateExample.tabs, hasLength(5));
      await tester.tap(find.byType(BackButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(AboutPage), findsNothing);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        tab,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final size in [const Size(320, 640), const Size(1200, 800)]) {
    testWidgets(
      'About scrolls at $size with double text size and real link destinations',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          const MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(2)),
              child: AboutPage(),
            ),
          ),
        );
        final links = tester.widgetList<Link>(find.byType(Link)).toList();
        expect(links.map((link) => link.uri.toString()), destinations.values);
        expect(links.every((link) => link.target == LinkTarget.blank), isTrue);
        for (final label in destinations.keys) {
          await Scrollable.ensureVisible(
            tester.element(find.text(label)),
            alignment: .5,
          );
          await tester.pump();
          expect(find.text(label).hitTestable(), findsOneWidget);
          final rect = tester.getRect(find.text(label));
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(size.width));
          expect(tester.takeException(), isNull);
        }
      },
    );
  }

  testWidgets(
    'every link launches its exact destination in the external browser',
    (tester) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        (call) async {
          calls.add(call);
          return true;
        },
      );
      await tester.pumpWidget(const MaterialApp(home: AboutPage()));
      for (final item in destinations.entries) {
        await Scrollable.ensureVisible(
          tester.element(find.text(item.key)),
          alignment: .5,
        );
        await tester.pump();
        await tester.tap(find.text(item.key));
        await tester.pump();
        expect(calls.last.method, 'launch');
        expect(calls.last.arguments['url'], item.value);
        expect(calls.last.arguments['useWebView'], isFalse);
        expect(calls.last.arguments['useSafariVC'], isFalse);
      }
      expect(calls, hasLength(5));
    },
  );

  for (final throws in [false, true]) {
    testWidgets(
      'launch failure ($throws) offers a working copy link fallback',
      (tester) async {
        String? copied;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          (_) async {
            if (throws) throw PlatformException(code: 'unavailable');
            return false;
          },
        );
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = call.arguments['text'] as String;
            }
            return null;
          },
        );
        await tester.pumpWidget(const MaterialApp(home: AboutPage()));
        await tester.tap(find.text('Visit my portfolio'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          find.text('Could not open the link. Copy it and try your browser.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Copy link'));
        await tester.pump();
        expect(copied, 'https://hensell.dev');
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('links support keyboard activation', (tester) async {
    String? opened;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        opened = call.arguments['url'] as String;
        return true;
      },
    );
    await tester.pumpWidget(const MaterialApp(home: AboutPage()));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(opened, 'https://hensell.dev');
  });
}
