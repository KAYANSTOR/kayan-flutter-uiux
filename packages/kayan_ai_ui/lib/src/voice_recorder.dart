import 'dart:async';
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';
import 'voice_controls.dart';

/// Injectable microphone boundary; returns mono PCM16 little-endian at 16 kHz.
abstract interface class KayanAudioInput {
  Future<bool> hasPermission();
  Future<Stream<Uint8List>> start();
  Future<void> stop();
  Future<void> cancel();
  Future<void> dispose();
}

class KayanDeviceAudioInput implements KayanAudioInput {
  final AudioRecorder _recorder = AudioRecorder();
  @override
  Future<bool> hasPermission() => _recorder.hasPermission();
  @override
  Future<Stream<Uint8List>> start() => _recorder.startStream(
    const RecordConfig(encoder: AudioEncoder.pcm16bits,
      sampleRate: 16000, numChannels: 1),
  );
  @override
  Future<void> stop() async { await _recorder.stop(); }
  @override
  Future<void> cancel() => _recorder.cancel();
  @override
  Future<void> dispose() => _recorder.dispose();
}

/// Local in-memory recording. No storage, network, or background recording.
/// Host must await close() when retiring the controller.
class KayanVoiceRecorder extends ChangeNotifier {
  KayanVoiceRecorder({KayanAudioInput? input,
    this.maxDuration = const Duration(seconds: 60)})
    : _input = input ?? KayanDeviceAudioInput() {
    if (maxDuration <= Duration.zero ||
        maxDuration > const Duration(minutes: 5)) {
      throw ArgumentError.value(maxDuration, 'maxDuration');
    }
  }

  final KayanAudioInput _input;
  final Duration maxDuration;
  final BytesBuilder _bytes = BytesBuilder(copy: true);
  final List<double> _samples = [];
  StreamSubscription<Uint8List>? _subscription;
  Timer? _timer;
  KayanVoiceState _state = KayanVoiceState.idle;
  bool _closed = false;
  int _generation = 0;
  bool _acceptTail = false;
  Completer<void>? _streamDone;
  Future<void> _queue = Future<void>.value();
  KayanVoiceState get state => _state;
  List<double> get samples => List.unmodifiable(_samples);
  Uint8List? _result;
  Uint8List? takeRecording() {
    final value = _result;
    _result = null;
    return value;
  }

  Future<void> _serialize(Future<void> Function() action) {
    final next = _queue.then((_) => action());
    _queue = next.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return next;
  }

  void _set(KayanVoiceState state) {
    _state = state;
    if (!_closed) notifyListeners();
  }

  Future<void> start() {
    final generation = _generation;
    return _serialize(() async {
    if (_closed || generation != _generation || _state == KayanVoiceState.recording) return;
    _result = null;
    _bytes.clear();
    _samples.clear();
    _set(KayanVoiceState.requestingPermission);
    try {
      if (!await _input.hasPermission()) {
        _set(KayanVoiceState.denied);
        return;
      }
      if (_closed || generation != _generation) {
        _set(KayanVoiceState.idle);
        return;
      }
      final stream = await _input.start();
      if (_closed || generation != _generation) {
        await _input.cancel();
        _set(KayanVoiceState.idle);
        return;
      }
      _set(KayanVoiceState.recording);
      _streamDone = Completer<void>();
      _subscription = stream.listen(_accept, onError: (Object _, StackTrace __) {
        if (!(_streamDone?.isCompleted ?? true)) _streamDone!.complete();
        unawaited(_serialize(() => _finish(discard: true, failed: true)));
      }, onDone: () {
        if (!(_streamDone?.isCompleted ?? true)) _streamDone!.complete();
        unawaited(stop());
      });
      _timer = Timer(maxDuration, () { unawaited(stop()); });
    } catch (_) {
      try { await _input.cancel(); } catch (_) {}
      _set(KayanVoiceState.error);
    }
    });
  }

  void _accept(Uint8List data) {
    if ((_state != KayanVoiceState.recording && !_acceptTail) || _closed) return;
    final limit = maxDuration.inMilliseconds * 32;
    final remaining = limit - _bytes.length;
    final count = data.length < remaining ? data.length : remaining;
    if (count > 0) _bytes.add(Uint8List.sublistView(data, 0, count));
    var peak = 0;
    final pcm = ByteData.sublistView(data);
    for (var i = 0; i + 1 < count; i += 2) {
      final value = pcm.getInt16(i, Endian.little).abs();
      if (value > peak) peak = value;
    }
    _samples.add((peak / 32768).clamp(0.0, 1.0).toDouble());
    if (_samples.length > 64) _samples.removeAt(0);
    notifyListeners();
    if (_bytes.length >= limit && _state == KayanVoiceState.recording) {
      _set(KayanVoiceState.stopping);
      unawaited(stop());
    }
  }

  Future<void> stop() => _serialize(() => _finish(discard: false));
  Future<void> cancel() {
    _generation++;
    return _serialize(() async {
      _result = null;
      await _finish(discard: true);
    });
  }

  Future<void> _finish({required bool discard, bool failed = false}) async {
    if (_state != KayanVoiceState.recording &&
        _state != KayanVoiceState.stopping) {
      return;
    }
    _acceptTail = !discard;
    _set(KayanVoiceState.stopping);
    _timer?.cancel();
    _timer = null;
    try {
      if (discard) {
        await _input.cancel();
      } else {
        await _input.stop();
        await _streamDone?.future.timeout(const Duration(seconds: 2));
      }
      if (!discard && !_closed) _result = _bytes.takeBytes();
      _set(failed ? KayanVoiceState.error : KayanVoiceState.idle);
    } catch (_) {
      _result = null;
      try { await _input.cancel(); } catch (_) {}
      _set(KayanVoiceState.error);
    } finally {
      _acceptTail = false;
      await _subscription?.cancel();
      _streamDone = null;
      _subscription = null;
      _bytes.clear();
      _samples.clear();
    }
  }

  Future<void>? _closing;
  Future<void> close() {
    _closed = true;
    return _closing ??= _serialize(() async {
      try {
        await _finish(discard: true);
      } finally {
        _result = null;
        await _input.dispose();
      }
    });
  }

  @override
  void dispose() {
    unawaited(close());
    super.dispose();
  }
}
