import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_ai_ui/kayan_ai_ui.dart';
void main() {
  testWidgets('waveform handles invalid and silent input', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: KayanWaveform(
      samples: [0, double.nan, 2], label: 'صوت'))));
    expect(tester.takeException(), isNull);
  });
}
