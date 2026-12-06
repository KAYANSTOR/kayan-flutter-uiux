import 'package:material_ui/material_ui.dart';
import 'advanced.dart';

enum KayanVoiceState { idle, requestingPermission, recording, stopping, denied, error }

/// Controlled voice UI: state and real microphone samples come from the host.
class KayanVoiceControls extends StatelessWidget {
  const KayanVoiceControls({
    super.key, required this.state, required this.statusLabel,
    required this.startLabel, required this.stopLabel, required this.cancelLabel,
    required this.onStart, required this.onStop, required this.onCancel,
    this.samples = const [],
  });

  final KayanVoiceState state;
  final String statusLabel, startLabel, stopLabel, cancelLabel;
  final VoidCallback onStart, onStop, onCancel;
  final List<double> samples;

  @override
  Widget build(BuildContext context) {
    final recording = state == KayanVoiceState.recording;
    final busy = state == KayanVoiceState.requestingPermission ||
        state == KayanVoiceState.stopping;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(liveRegion: true, child: Text(statusLabel)),
        if (recording) KayanWaveform(samples: samples, label: statusLabel),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.icon(
            onPressed: busy ? null : recording ? onStop : onStart,
            icon: Icon(recording ? Icons.stop : Icons.mic),
            label: Text(recording ? stopLabel : startLabel),
          ),
          if (recording)
            OutlinedButton(onPressed: onCancel, child: Text(cancelLabel)),
        ]),
      ],
    );
  }
}
