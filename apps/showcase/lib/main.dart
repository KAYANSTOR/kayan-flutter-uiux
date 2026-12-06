import 'package:material_ui/material_ui.dart';
import 'package:kayan_ui/kayan_ui.dart';
import 'package:kayan_motion/kayan_motion.dart';
import 'package:kayan_effects/kayan_effects.dart';
import 'package:kayan_ai_ui/kayan_ai_ui.dart';
import 'package:kayan_icons/kayan_icons.dart';

import 'template_gallery.dart';

void main() => runApp(const ShowcaseApp());
class ShowcaseApp extends StatefulWidget {
  const ShowcaseApp({super.key});
  @override
  State<ShowcaseApp> createState() => _ShowcaseAppState();
}
class _ShowcaseAppState extends State<ShowcaseApp> {
  bool dark = false, arabic = true;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: Locale(arabic ? 'ar' : 'en'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: kayanTheme(brightness: Brightness.light),
    darkTheme: kayanTheme(brightness: Brightness.dark),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: ShowcasePage(arabic: arabic, dark: dark,
      onDark: () => setState(() => dark = !dark),
      onLocale: () => setState(() => arabic = !arabic)));
}
class ShowcasePage extends StatefulWidget {
  const ShowcasePage({super.key, required this.arabic, required this.dark,
    required this.onDark, required this.onLocale});
  final bool arabic, dark;
  final VoidCallback onDark, onLocale;
  @override
  State<ShowcasePage> createState() => _ShowcasePageState();
}
class _ShowcasePageState extends State<ShowcasePage> {
  int index = 0;
  int motionReplay = 0;
  double springTarget = .5;
  double rating = 3;
  bool loading = false, selected = false, visible = true, glass = true;
  KayanAgentState state = KayanAgentState.idle;
  String tr(String ar, String en) => widget.arabic ? ar : en;
  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final pages = [
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        KayanButton(label: tr('حفظ','Save'), icon: Icons.save, loading: loading,
          loadingLabel: tr('جارٍ الحفظ','Saving'), onPressed: () async {
            setState(() => loading = true);
            await Future<void>.delayed(const Duration(milliseconds: 700));
            if (mounted) setState(() => loading = false);
          }),
        const SizedBox(height: 12),
        KayanButton(label: tr('نافذة سفلية','Bottom sheet'), kind: KayanButtonKind.secondary,
          onPressed: () => showKayanSheet<void>(context, builder: (_) => Padding(
            padding: const EdgeInsets.all(24), child: Text(tr('محتوى النافذة','Sheet content'))))),
        const SizedBox(height: 12),
        KayanCard(child: KayanField(label: tr('اسم المستخدم','Username'))),
        KayanSwipeConfirm(label: tr('اسحب للتأكيد','Swipe to confirm'), confirmLabel: tr('تأكيد','Confirm'), onConfirm: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('تم التأكيد','Confirmed'))))),
        KayanAnimatedIcon(selected: selected, label: tr('المفضلة','Favorite'),
          inactive: Icons.favorite_border, active: Icons.favorite,
          onPressed: () => setState(() => selected = !selected)),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SwitchListTile(title: Text(tr('إظهار الحركة','Reveal')), value: visible,
          onChanged: (v) => setState(() => visible = v)),
        KayanReveal(visible: visible, child: KayanCard(child: Text(tr('عنصر متحرك','Animated content')))),
        KayanPress(label: tr('اضغط','Press'), onTap: () => setState(() => visible = !visible),
          child: KayanCard(child: Text(tr('تفاعل الضغط','Press interaction')))),
        SizedBox(height: 100, child: KayanMesh(enabled: glass, a: s.primaryContainer, b: s.secondaryContainer, c: s.tertiaryContainer, child: Center(child: Text(tr('تدرج GPU','GPU gradient'))))),
        Center(child: KayanLottieAsset(key: ValueKey(motionReplay),
          asset: 'assets/kayan_success.json', label: tr('نجاح','Success'),
          width: 128, height: 128, fallback: Icon(Icons.check_circle_outline,
            size: 64, color: s.primary))),
        TextButton(onPressed: () => setState(() => motionReplay++),
          child: Text(tr('إعادة الحركة','Replay animation'))),
        KayanCard(child: Column(children: [
          Text(tr('تقييم تفاعلي — Rive','Interactive rating — Rive')),
          KayanRiveAsset(
            asset: 'assets/rive_rating.riv',
            label: tr('نجوم التقييم التجريبية','Demo rating stars'),
            width: 280, height: 120,
            fallback: Wrap(children: List.generate(5, (i) => Icon(
              i < rating ? Icons.star : Icons.star_border,
              color: s.primary))),
          ),
          Slider(value: rating, min: 1, max: 5, divisions: 4,
            label: rating.round().toString(),
            onChanged: (value) => setState(() => rating = value)),
          Text(tr('التقييم الرقمي مستقل عن الرسم التجريبي',
            'Numeric rating is independent of the demo artwork')),
        ])),
        KayanInteractiveTilt(child: KayanCard(child: Padding(
          padding: const EdgeInsets.all(24), child: Column(children: [
            Icon(Icons.layers_outlined, size: 48, color: s.primary),
            Text(tr('بطاقة ثلاثية الأبعاد','3D interactive card')),
            Text(tr('المس البطاقة أو حرك المؤشر','Touch or hover the card')),
          ])))),
        KayanCard(child: Column(children: [
          Text(tr('استجابة نابضية','Spring response')),
          KayanSpringValue(value: springTarget, builder: (context, value) =>
            LinearProgressIndicator(value: value)),
          Slider(value: springTarget, onChanged: (value) =>
            setState(() => springTarget = value)),
        ])),
        SwitchListTile(title: Text(tr('الزجاج','Glass')), value: glass,
          onChanged: (v) => setState(() => glass = v)),
        SizedBox(height: 140, child: KayanGradient(colors: [s.primaryContainer,s.tertiaryContainer],
          child: Stack(fit: StackFit.expand, children: [
            KayanParticles(progress: 0, color: s.primary),
            Center(child: KayanLiquidGlassLayer(enabled: glass,
              child: KayanLiquidGlassSurface(enabled: glass, child: Padding(
                padding: const EdgeInsets.all(24), child: Text(tr('زجاج سائل','Liquid glass')))))),
          ]))),
      ]),
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: KayanAgentOrb(state: state, label: state.name,
          onTap: () => setState(() => state = KayanAgentState.values[(state.index + 1) % KayanAgentState.values.length]))),
        Wrap(spacing: 8, runSpacing: 8, children: KayanAgentState.values.map((v) =>
          ChoiceChip(label: Text(v.name), selected: state == v, onSelected: (_) => setState(() => state = v))).toList()),
        KayanToolCard(title: tr('أداة البحث','Search tool'), status: state.name),
        KayanStreamingText(text: tr('مرحبًا بك في كيان','Welcome to Kayan'), streaming: state == KayanAgentState.writing,
          statusLabel: tr('جارٍ الكتابة','Writing')),
        SizedBox(height: 160, child: KayanFloatingAssistant(state: state,
          label: tr('المساعد','Assistant'), onTap: () => setState(() => state = KayanAgentState.thinking))),
        KayanWaveform(samples: const [0,.3,.6,.9,.5,.2,0], label: tr('موجة تجريبية','Demo waveform')),
      ]),
      KayanTemplateGallery(arabic: widget.arabic),
    ];
    return KayanAdaptiveNavigation(index: index, onSelected: (v) => setState(() => index = v),
      destinations: [
        NavigationDestination(icon: const Icon(KayanIcons.home), label: tr('المكونات','Components')),
        NavigationDestination(icon: const Icon(Icons.animation), label: tr('الحركة','Motion')),
        NavigationDestination(icon: const Icon(KayanIcons.assistant), label: tr('المساعد','Assistant')),
        NavigationDestination(icon: const Icon(Icons.dashboard_customize_outlined), label: tr('القوالب','Templates')),
      ], child: SafeArea(child: Column(children: [
        Row(children: [const SizedBox(width: 16), const Expanded(child: Text('Kayan Showcase')),
          IconButton(tooltip: tr('اللغة','Language'), onPressed: widget.onLocale, icon: const Icon(Icons.language)),
          IconButton(tooltip: tr('الثيم','Theme'), onPressed: widget.onDark,
            icon: Icon(widget.dark ? Icons.light_mode : Icons.dark_mode))]),
        Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [pages[index]])),
      ])));
  }
}


