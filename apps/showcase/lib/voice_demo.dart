import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:kayan_ai_ui/kayan_ai_ui.dart';

/// Opt-in microphone preview; captured audio is never uploaded or saved.
class KayanVoiceDemo extends StatefulWidget {
  const KayanVoiceDemo({super.key, required this.arabic});
  final bool arabic;
  @override
  State<KayanVoiceDemo> createState() => _KayanVoiceDemoState();
}

class _KayanVoiceDemoState extends State<KayanVoiceDemo>
    with WidgetsBindingObserver {
  late final recorder = KayanVoiceRecorder(maxDuration: const Duration(seconds: 30));
  int? recordedBytes;
  String tr(String ar, String en) => widget.arabic ? ar : en;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    recorder.addListener(onRecorderChanged);
  }

  void onRecorderChanged() {
    if (!mounted) return;
    final result = recorder.takeRecording();
    setState(() {
      if (result != null) recordedBytes = result.length;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      unawaited(recorder.cancel());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    recorder.removeListener(onRecorderChanged);
    recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final status = switch (recorder.state) {
      KayanVoiceState.idle => tr('جاهز للتسجيل', 'Ready to record'),
      KayanVoiceState.requestingPermission => tr('طلب إذن الميكروفون', 'Requesting microphone access'),
      KayanVoiceState.recording => tr('جارٍ التسجيل المحلي', 'Recording locally'),
      KayanVoiceState.stopping => tr('جارٍ الإيقاف', 'Stopping'),
      KayanVoiceState.denied => tr('لم يُمنح إذن الميكروفون', 'Microphone access denied'),
      KayanVoiceState.error => tr('تعذر التسجيل', 'Recording failed'),
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(tr('اختبار الميكروفون — 30 ثانية كحد أقصى، دون حفظ أو رفع',
        'Microphone test — up to 30 seconds, no storage or upload')),
      KayanVoiceControls(
        state: recorder.state, statusLabel: status, samples: recorder.samples,
        startLabel: tr('ابدأ التسجيل', 'Start recording'),
        stopLabel: tr('إيقاف', 'Stop'), cancelLabel: tr('إلغاء', 'Cancel'),
        onStart: () {
          setState(() => recordedBytes = null);
          unawaited(recorder.start());
        },
        onStop: () => unawaited(recorder.stop()),
        onCancel: () => unawaited(recorder.cancel()),
      ),
      if (recordedBytes != null)
        Text(tr('تم التقاط $recordedBytes بايت ثم التخلص منها',
          'Captured $recordedBytes bytes, then discarded')),
    ]);
  }
}
