import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayan_ai_ui/kayan_ai_ui.dart';

class FakeInput implements KayanAudioInput {
  FakeInput({this.allowed = true});
  final bool allowed;
  final controller = StreamController<Uint8List>();
  int starts = 0, stops = 0, cancels = 0;
  @override
  Future<bool> hasPermission() async => allowed;
  @override
  Future<Stream<Uint8List>> start() async {
    starts++;
    return controller.stream;
  }
  @override
  Future<void> stop() async { stops++; await controller.close(); }
  @override
  Future<void> cancel() async { cancels++; }
  @override
  Future<void> dispose() async { if (!controller.isClosed) unawaited(controller.close()); }
}

void main() {
  test('denied permission never opens microphone', () async {
    final input = FakeInput(allowed: false);
    final recorder = KayanVoiceRecorder(input: input);
    await recorder.start();
    expect(recorder.state, KayanVoiceState.denied);
    expect(input.starts, 0);
    await recorder.close();
    recorder.dispose();
  });
  test('records real bytes, exposes peak, and returns data once', () async {
    final input = FakeInput();
    final recorder = KayanVoiceRecorder(input: input);
    await recorder.start();
    input.controller.add(Uint8List.fromList([0, 64, 0, 0]));
    await Future<void>.delayed(Duration.zero);
    expect(recorder.samples, [.5]);
    await recorder.stop();
    expect(recorder.takeRecording(), [0, 64, 0, 0]);
    expect(recorder.takeRecording(), isNull);
    expect(input.stops, 1);
    await recorder.close();
    recorder.dispose();
  });
  test('cancel discards captured bytes', () async {
    final input = FakeInput();
    final recorder = KayanVoiceRecorder(input: input);
    await recorder.start();
    input.controller.add(Uint8List.fromList([0, 64]));
    await Future<void>.delayed(Duration.zero);
    await recorder.cancel();
    expect(recorder.takeRecording(), isNull);
    expect(input.cancels, 1);
    await recorder.close();
    recorder.dispose();
  });
}
