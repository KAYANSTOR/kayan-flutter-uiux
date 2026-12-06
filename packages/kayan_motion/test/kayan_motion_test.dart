import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_motion/kayan_motion.dart';
void main() {
testWidgets('reduce motion disables transition duration', (tester) async {
  await tester.pumpWidget(MaterialApp(home: MediaQuery(data: const MediaQueryData(disableAnimations: true),
    child: Builder(builder: (context) {
      expect(KayanMotion.duration(context, KayanMotion.standard), Duration.zero);
      return const SizedBox();
    }))));
});
}
