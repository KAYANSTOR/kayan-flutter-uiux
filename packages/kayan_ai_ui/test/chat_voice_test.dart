import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kayan_ai_ui/kayan_ai_ui.dart';

void main() {
  testWidgets('composer sends trimmed nonempty text and supports stopping', (tester) async {
    final controller = TextEditingController();
    final sent = <String>[];
    var stops = 0;
    Widget host(bool streaming) => MaterialApp(home: Scaffold(body:
      KayanChatComposer(controller: controller, onSend: sent.add,
        streaming: streaming, onStop: () => stops++)));
    await tester.pumpWidget(host(false));
    await tester.tap(find.byTooltip('إرسال'));
    expect(sent, isEmpty);
    await tester.enterText(find.byType(TextField), '  مرحبا  ');
    await tester.pump();
    await tester.tap(find.byTooltip('إرسال'));
    expect(sent, ['مرحبا']);
    await tester.pumpWidget(host(true));
    await tester.tap(find.byTooltip('إيقاف الرد'));
    expect(stops, 1);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });

  testWidgets('voice controls expose only valid actions for each state', (tester) async {
    var starts = 0, stops = 0, cancels = 0;
    Widget host(KayanVoiceState state) => MaterialApp(home: Scaffold(body:
      KayanVoiceControls(state: state, statusLabel: state.name,
        startLabel: 'Start', stopLabel: 'Stop', cancelLabel: 'Cancel',
        onStart: () => starts++, onStop: () => stops++, onCancel: () => cancels++)));
    await tester.pumpWidget(host(KayanVoiceState.denied));
    await tester.tap(find.text('Start'));
    expect(starts, 1);
    await tester.pumpWidget(host(KayanVoiceState.recording));
    expect(find.byType(KayanWaveform), findsOneWidget);
    await tester.tap(find.text('Stop'));
    await tester.tap(find.text('Cancel'));
    expect(stops, 1);
    expect(cancels, 1);
    await tester.pumpWidget(host(KayanVoiceState.stopping));
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });
}
