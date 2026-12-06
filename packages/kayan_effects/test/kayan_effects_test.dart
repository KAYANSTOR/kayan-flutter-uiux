import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_effects/kayan_effects.dart';
void main() {
testWidgets('glass fallback does not use backdrop filter', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: KayanGlass(enabled: false, child: Text('test'))));
  expect(find.byType(BackdropFilter), findsNothing);
});
}
