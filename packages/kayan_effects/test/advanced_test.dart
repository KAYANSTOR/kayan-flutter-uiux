import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_effects/kayan_effects.dart';
void main() {
  testWidgets('mesh fallback renders without shader when disabled', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: KayanMesh(
      enabled: false, a: Colors.red, b: Colors.green, c: Colors.blue, child: Text('fallback')))));
    expect(find.text('fallback'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
