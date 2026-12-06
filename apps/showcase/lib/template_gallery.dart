import 'package:material_ui/material_ui.dart';
import 'package:kayan_ui/kayan_ui.dart';
import 'package:kayan_ai_ui/kayan_ai_ui.dart';

enum DemoTemplate { dashboard, pos, assistant, ecommerce, settings }

/// Interactive UI examples; they intentionally do not store real transactions.
class KayanTemplateGallery extends StatefulWidget {
  const KayanTemplateGallery({super.key, required this.arabic});
  final bool arabic;
  @override
  State<KayanTemplateGallery> createState() => _KayanTemplateGalleryState();
}
class _KayanTemplateGalleryState extends State<KayanTemplateGallery> {
  DemoTemplate selected = DemoTemplate.dashboard;
  final amount = TextEditingController();
  final message = TextEditingController();
  bool notifications = true;
  int cart = 0;
  String reply = '';
  String tr(String ar, String en) => widget.arabic ? ar : en;
  String label(DemoTemplate v) => switch (v) {
    DemoTemplate.dashboard => tr('لوحة المعلومات','Dashboard'),
    DemoTemplate.pos => tr('نقطة البيع','POS'),
    DemoTemplate.assistant => tr('المساعد','Assistant'),
    DemoTemplate.ecommerce => tr('المتجر','Store'),
    DemoTemplate.settings => tr('الإعدادات','Settings'),
  };
  void notice(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  @override
  void dispose() { amount.dispose(); message.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final demo = switch (selected) {
      DemoTemplate.dashboard => KayanAdaptiveGrid(children: [
        KayanMetricCard(title: tr('إيراد تجريبي','Demo revenue'), value: '12,500', icon: Icons.payments_outlined),
        KayanMetricCard(title: tr('طلبات تجريبية','Demo orders'), value: '24', icon: Icons.inventory_2_outlined),
        KayanMetricCard(title: tr('عملاء تجريبيون','Demo customers'), value: '18', icon: Icons.people_outline),
      ]),
      DemoTemplate.pos => KayanCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        KayanField(label: tr('المبلغ','Amount'), controller: amount, keyboardType: TextInputType.number),
        const SizedBox(height: 12),
        KayanButton(label: tr('محاكاة الدفع','Simulate payment'), onPressed: () {
          final value = double.tryParse(amount.text);
          if (value == null || !value.isFinite || value <= 0) {
            notice(tr('أدخل مبلغًا صحيحًا','Enter a valid amount'));
          } else {
            notice(tr('محاكاة فقط — لم يُخصم مبلغ','Demo only — no charge'));
          }
        }),
      ])),
      DemoTemplate.assistant => KayanCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        KayanField(label: tr('رسالة تجريبية','Demo message'), controller: message),
        KayanButton(label: tr('عرض','Show'), onPressed: () => setState(() => reply = message.text)),
        KayanStreamingText(text: reply),
      ])),
      DemoTemplate.ecommerce => KayanCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr('عنصر تجريبي','Demo product'), style: Theme.of(context).textTheme.titleLarge),
        Text(tr('السلة: ','Cart: ') + cart.toString()),
        KayanButton(label: tr('إضافة للسلة','Add to cart'), onPressed: () => setState(() => cart++)),
        KayanButton(label: tr('تفريغ','Clear'), kind: KayanButtonKind.secondary,
          onPressed: cart == 0 ? null : () => setState(() => cart = 0)),
      ])),
      DemoTemplate.settings => KayanCard(child: SwitchListTile(
        title: Text(tr('الإشعارات (محاكاة)','Notifications (demo)')),
        value: notifications, onChanged: (v) => setState(() => notifications = v))),
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(tr('قوالب تفاعلية — بيانات تجريبية فقط','Interactive templates — demo data only')),
      DropdownButton<DemoTemplate>(isExpanded: true, value: selected,
        items: DemoTemplate.values.map((v) => DropdownMenuItem(value: v, child: Text(label(v)))).toList(),
        onChanged: (v) { if (v != null) setState(() => selected = v); }),
      const SizedBox(height: 16), demo,
    ]);
  }
}

