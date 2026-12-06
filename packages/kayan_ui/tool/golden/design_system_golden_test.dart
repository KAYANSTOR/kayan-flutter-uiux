import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kayan_ui/kayan_ui.dart';

void main() {
  setUpAll(() async {
    final bytes = await File('tool/golden/fonts/Tajawal-Regular.ttf').readAsBytes();
    final loader = FontLoader('KayanGolden')
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  });
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('design system $brightness $direction', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(390, 720);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final rtl = direction == TextDirection.rtl;
        final base = kayanTheme(brightness: brightness);
        await tester.pumpWidget(MaterialApp(
          theme: base.copyWith(
            textTheme: base.textTheme.apply(fontFamily: 'KayanGolden'),
            primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'KayanGolden'),
          ),
          home: Scaffold(body: Directionality(textDirection: direction,
            child: RepaintBoundary(key: const ValueKey('golden'), child:
              ColoredBox(color: base.scaffoldBackgroundColor, child:
                Padding(padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      KayanCard(child: Text(rtl ? 'كيان — نظام التصميم' : 'Kayan — design system')),
                      const SizedBox(height: 12),
                      KayanButton(label: rtl ? 'حفظ' : 'Save', onPressed: () {}),
                      const SizedBox(height: 12),
                      KayanField(label: rtl ? 'الاسم' : 'Name'),
                      const SizedBox(height: 12),
                      KayanCard(child: Text(rtl ? 'جاهز للاستخدام' : 'Ready to use')),
                    ],
                  ),
                ),
              ),
            ),
          )),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(find.byKey(const ValueKey('golden')),
          matchesGoldenFile('baselines/${brightness.name}_${direction.name}.png'));
      });
    }
  }
}
