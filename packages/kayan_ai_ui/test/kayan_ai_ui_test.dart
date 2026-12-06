import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_ai_ui/kayan_ai_ui.dart';
void main() {
testWidgets('agent error state renders', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: Scaffold(body: KayanAgentOrb(
    state: KayanAgentState.error, label: 'خطأ'))));
  expect(find.byIcon(Icons.error_outline), findsOneWidget);
});
}
