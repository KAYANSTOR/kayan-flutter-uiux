import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_icons/kayan_icons.dart';
void main() {
testWidgets('selected icon renders', (tester) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: KayanAnimatedIcon(selected: true,
    label: 'حفظ', inactive: Icons.favorite_border, active: Icons.favorite, onPressed: () {}))));
  expect(find.byIcon(Icons.favorite), findsOneWidget);
});
}
