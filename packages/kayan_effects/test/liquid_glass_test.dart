import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_effects/kayan_effects.dart';

void main() {
  testWidgets('high contrast keeps an accessible opaque surface', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MediaQuery(
      data: MediaQueryData(highContrast: true),
      child: Center(child: KayanLiquidGlassLayer(
        child: KayanLiquidGlassSurface(child: Text('زجاج')),
      )),
    )));
    expect(find.text('زجاج'), findsOneWidget);
    expect(find.byType(DecoratedBox), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  testWidgets('disabled glass keeps content and input', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Center(
      child: KayanLiquidGlassLayer(enabled: false,
        child: KayanLiquidGlassSurface(enabled: false,
          child: TextButton(onPressed: () => taps++, child: const Text('OK')))),
    ))));
    await tester.tap(find.text('OK'));
    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });
}
