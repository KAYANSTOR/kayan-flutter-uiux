import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_showcase/main.dart';
void main() {
  testWidgets('Arabic showcase opens', (tester) async {
    await tester.pumpWidget(const ShowcaseApp());
    await tester.pumpAndSettle();
    expect(find.text('حفظ'), findsOneWidget);
  });
}
