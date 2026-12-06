import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_motion/kayan_motion.dart';
import 'package:lottie/lottie.dart';

const poster = ValueKey('poster');

Widget host({bool reduced = false, bool active = true, bool tickers = true}) =>
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: TickerMode(
            enabled: tickers,
            child: Center(
              child: KayanLottieAsset(
                asset: 'assets/intentionally_missing.json',
                label: 'حركة توضيحية',
                fallback: const Icon(Icons.image, key: poster),
                width: 100,
                height: 80,
                active: active,
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('reduced motion uses bounded static poster', (tester) async {
    await tester.pumpWidget(host(reduced: true));
    expect(find.byKey(poster), findsOneWidget);
    expect(find.byType(LottieBuilder), findsNothing);
    expect(tester.getSize(find.byType(KayanLottieAsset)), const Size(100, 80));
    expect(tester.takeException(), isNull);
  });
  testWidgets('inactive or muted subtree skips player', (tester) async {
    await tester.pumpWidget(host(active: false));
    expect(find.byType(LottieBuilder), findsNothing);
    await tester.pumpWidget(host(tickers: false));
    expect(find.byType(LottieBuilder), findsNothing);
    expect(find.byKey(poster), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('missing asset displays poster', (tester) async {
    await tester.pumpWidget(host());
    await tester.pumpAndSettle();
    expect(find.byKey(poster), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
