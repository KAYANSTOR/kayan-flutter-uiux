import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

import '../tester_extensions.dart';

void main() {
  testWidgets('ScaleEffect: filtering remains opt-in across presets', (
    tester,
  ) async {
    for (final animation in [
      const FlutterLogo().animate().scale(filterQuality: FilterQuality.medium),
      const FlutterLogo().animate().scaleX(filterQuality: FilterQuality.medium),
      const FlutterLogo().animate().scaleY(filterQuality: FilterQuality.medium),
      const FlutterLogo().animate().scaleXY(
        filterQuality: FilterQuality.medium,
      ),
    ]) {
      await tester.pumpWidget(animation);
      final transform = tester.widget<Transform>(find.byType(Transform));
      expect(transform.filterQuality, FilterQuality.medium);
      await tester.pumpWidget(const SizedBox());
    }
    await tester.pumpWidget(const FlutterLogo().animate().scale());
    expect(
      tester.widget<Transform>(find.byType(Transform)).filterQuality,
      isNull,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('ScaleEffect: scale', (tester) async {
    final animation = const FlutterLogo().animate().scale(
      duration: 1000.ms,
      end: const Offset(0.5, 2),
    );

    // Check halfway,
    await tester.pumpAnimation(animation, initialDelay: 500.ms);
    _verifyScale(tester, 0.75, 1.5);
  });

  testWidgets('ScaleEffect: scaleXY', (tester) async {
    final animation = const FlutterLogo().animate().scaleXY(
      duration: 1000.ms,
      end: 2,
    );

    // Check halfway,
    await tester.pumpAnimation(animation, initialDelay: 500.ms);
    _verifyScale(tester, 1.5, 1.5);
  });

  testWidgets('ScaleEffect: scaleX', (tester) async {
    final animation = const FlutterLogo().animate().scaleX(
      duration: 1000.ms,
      end: 2,
    );

    // Check halfway,
    await tester.pumpAnimation(animation, initialDelay: 500.ms);
    _verifyScale(tester, 1.5, 1);
  });

  testWidgets('ScaleEffect: scaleY', (tester) async {
    final animation = const FlutterLogo().animate().scaleY(
      duration: 1000.ms,
      end: 2,
    );

    // Check halfway,
    await tester.pumpAnimation(animation, initialDelay: 500.ms);
    _verifyScale(tester, 1, 1.5);
  });
}

_verifyScale(WidgetTester tester, double x, double y) async {
  Matrix4 expectedMatrix = Transform.scale(scaleX: x, scaleY: y).transform;
  tester.expectWidgetWithBool<Transform>(
    (o) => o.transform == expectedMatrix,
    true,
    'scale',
  );
}
