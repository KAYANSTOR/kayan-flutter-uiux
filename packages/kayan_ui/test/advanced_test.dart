import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_ui/kayan_ui.dart';
void main() {
  testWidgets('async action does not run twice while pending', (tester) async {
    final pending = Completer<void>();
    var calls = 0;
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: KayanAsyncButton(
      label: 'حفظ', action: () { calls++; return pending.future; },
      onError: (_, __) {}))));
    await tester.tap(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    expect(calls, 1);
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('حفظ'), findsOneWidget);
  });
  testWidgets('adaptive grid does not overflow at RTL phone width', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Directionality(
      textDirection: TextDirection.rtl, child: SizedBox(width: 320, child: KayanAdaptiveGrid(
        children: [Text('عنصر أول'), Text('عنصر ثان')]))))));
    expect(tester.takeException(), isNull);
  });
}
