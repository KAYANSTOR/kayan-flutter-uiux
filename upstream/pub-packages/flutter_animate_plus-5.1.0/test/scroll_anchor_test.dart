import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final axis in Axis.values) {
    testWidgets(
      'anchors use viewport geometry on $axis and remain stable while scrolling',
      (tester) async {
        final key = GlobalKey();
        final controller = ScrollController();
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: SizedBox(
                width: 200,
                height: 200,
                child: SingleChildScrollView(
                  controller: controller,
                  scrollDirection: axis,
                  child: Flex(
                    direction: axis,
                    children: [
                      const SizedBox(width: 300, height: 300),
                      SizedBox(key: key, width: 100, height: 100),
                      const SizedBox(width: 400, height: 400),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        expect(ScrollAdapter.getPosition(key.currentContext!), 300);
        expect(
          ScrollAdapter.getPosition(key.currentContext!, alignment: 0.5),
          250,
        );
        expect(
          ScrollAdapter.getPosition(key.currentContext!, offset: -100),
          200,
        );
        controller.jumpTo(150);
        await tester.pump();
        expect(ScrollAdapter.getPosition(key.currentContext!), 300);
        expect(ScrollAdapter.getPosition(key.currentContext!, offset: -999), 0);
        expect(
          ScrollAdapter.getPosition(key.currentContext!, offset: 999),
          600,
        );
        await tester.pumpWidget(const SizedBox());
        controller.dispose();
      },
    );
  }
  testWidgets('outside a viewport returns null; invalid inputs fail clearly', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(SizedBox(key: key));
    expect(ScrollAdapter.getPosition(key.currentContext!), isNull);
    expect(
      () => ScrollAdapter.getPosition(key.currentContext!, alignment: -1),
      throwsArgumentError,
    );
  });
}
