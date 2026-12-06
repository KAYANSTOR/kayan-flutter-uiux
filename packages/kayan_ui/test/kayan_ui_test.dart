import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_ui/kayan_ui.dart';
void main() {
testWidgets('loading prevents duplicate action', (tester) async {
  var calls = 0;
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: KayanButton(label: 'حفظ',
    loading: true, onPressed: () => calls++))));
  await tester.tap(find.byType(FilledButton));
  expect(calls, 0);
});
}
