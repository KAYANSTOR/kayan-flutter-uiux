import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flare_bottom_bar/flare_bottom_bar.dart';

void main() {
  testWidgets('FlareBottomBar renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: FlareBottomBar(
            currentIndex: 0,
            onTap: (index) {},
            items: const [
              FlareBarItem(icon: Icons.ac_unit, title: 'Cold'),
              FlareBarItem(icon: Icons.access_alarm, title: 'Time'),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(FlareBottomBar), findsOneWidget);
    expect(find.byIcon(Icons.ac_unit), findsOneWidget);
    expect(find.byIcon(Icons.access_alarm), findsOneWidget);
  });
}
