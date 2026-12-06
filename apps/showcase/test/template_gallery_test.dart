import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kayan_showcase/template_gallery.dart';

void main() {
  for (final arabic in [true, false]) {
    testWidgets('all five templates remain usable, arabic=$arabic', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: Directionality(
          textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
          child: ListView(children: [KayanTemplateGallery(arabic: arabic)]),
        )),
      ));
      final labels = arabic
        ? ['لوحة المعلومات', 'نقطة البيع', 'المساعد', 'المتجر', 'الإعدادات']
        : ['Dashboard', 'POS', 'Assistant', 'Store', 'Settings'];
      final expected = arabic
        ? ['إيراد تجريبي', 'محاكاة الدفع', 'رسالة تجريبية', 'إضافة للسلة', 'الإشعارات (محاكاة)']
        : ['Demo revenue', 'Simulate payment', 'Demo message', 'Add to cart', 'Notifications (demo)'];
      for (var i = 0; i < labels.length; i++) {
        await tester.tap(find.byType(DropdownButton<DemoTemplate>));
        await tester.pumpAndSettle();
        await tester.tap(find.text(labels[i]).last);
        await tester.pumpAndSettle();
        expect(find.text(expected[i]), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
