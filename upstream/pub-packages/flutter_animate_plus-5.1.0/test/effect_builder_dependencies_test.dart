import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';

class _TrackingNotifier extends ValueNotifier<double> {
  _TrackingNotifier() : super(0);

  bool get hasSubscriptions => hasListeners;
}

void main() {
  testWidgets(
    'toggle builder updates inherited dependencies without toggling',
    (tester) async {
      final animation = _TrackingNotifier();
      var builds = 0;
      final AnimatedBuilder widget = const Effect().getToggleBuilder(
        animation: animation,
        child: const SizedBox(),
        toggle: () => animation.value >= .5,
        builder: (context, value, child) {
          builds++;
          return SizedBox(width: MediaQuery.sizeOf(context).width);
        },
      );
      Widget host(double width) => MediaQuery(
        data: MediaQueryData(size: Size(width, 100)),
        child: widget,
      );
      await tester.pumpWidget(host(100));
      expect(tester.widget<SizedBox>(find.byType(SizedBox)).width, 100);
      animation.value = .2;
      await tester.pump();
      expect(builds, 1);
      await tester.pumpWidget(host(200));
      expect(tester.widget<SizedBox>(find.byType(SizedBox)).width, 200);
      expect(builds, 2);
      animation.value = .8;
      await tester.pump();
      expect(builds, 3);
      await tester.pumpWidget(const SizedBox());
      expect(animation.hasSubscriptions, isFalse);
      animation.dispose();
    },
  );
}
