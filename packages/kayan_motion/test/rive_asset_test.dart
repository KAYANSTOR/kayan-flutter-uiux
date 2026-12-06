import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_motion/kayan_motion.dart';
import 'package:rive/rive.dart' as rive;

void main() {
  for (final mode in ['reduced', 'inactive', 'ticker']) {
    testWidgets('Rive avoids native loading when $mode', (tester) async {
      await tester.pumpWidget(MaterialApp(home: MediaQuery(
        data: MediaQueryData(disableAnimations: mode == 'reduced'),
        child: TickerMode(enabled: mode != 'ticker',
          child: Center(child: KayanRiveAsset(
            asset: 'missing.riv', label: 'حركة',
            width: 120, height: 80, active: mode != 'inactive',
            fallback: const Text('بديل'),
          )),
        ),
      )));
      expect(find.text('بديل'), findsOneWidget);
      expect(find.byType(rive.RiveWidgetBuilder), findsNothing);
      expect(tester.getSize(find.byType(KayanRiveAsset)), const Size(120, 80));
      expect(tester.takeException(), isNull);
    });
  }
}
