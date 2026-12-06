import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:kayan_ai_ui/kayan_ai_ui.dart';

/// Local deterministic preview; no backend, microphone or network access.
class KayanChatDemo extends StatefulWidget {
  const KayanChatDemo({super.key, required this.arabic});
  final bool arabic;
  @override
  State<KayanChatDemo> createState() => _KayanChatDemoState();
}

class _KayanChatDemoState extends State<KayanChatDemo> {
  final controller = TextEditingController();
  Timer? timer;
  String message = '', response = '';
  bool streaming = false;
  String tr(String ar, String en) => widget.arabic ? ar : en;

  void stop() {
    timer?.cancel();
    timer = null;
    if (mounted) setState(() => streaming = false);
  }

  void send(String text) {
    stop();
    controller.clear();
    final parts = tr(
      '## رد تجريبي\n\n**تم استلام الرسالة**.\n\n- عرض تدريجي\n- نص قابل للتحديد\n\n```dart\nfinal ready = true;\n```',
      '## Demo response\n\n**Message received**.\n\n- Streaming display\n- Selectable text\n\n```dart\nfinal ready = true;\n```',
    ).split(' ');
    setState(() {
      message = text;
      response = '';
      streaming = true;
    });
    var index = 0;
    timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() => response += (index == 0 ? '' : ' ') + parts[index++]);
      if (index == parts.length) stop();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr('معاينة محلية للمحادثة، دون اتصال بخادم',
          'Local chat preview, no backend connection')),
        const SizedBox(height: 8),
        if (message.isNotEmpty)
          Align(alignment: AlignmentDirectional.centerEnd,
            child: DecoratedBox(
              decoration: BoxDecoration(color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(18)),
              child: Padding(padding: const EdgeInsets.all(12), child: Text(message)),
            )),
        if (response.isNotEmpty || streaming)
          Padding(padding: const EdgeInsets.symmetric(vertical: 12),
            child: KayanStreamingMarkdown(text: response, streaming: streaming,
              statusLabel: tr('جارٍ الكتابة', 'Writing'))),
        KayanChatComposer(controller: controller, onSend: send,
          streaming: streaming, onStop: stop,
          hint: tr('اكتب رسالة تجريبية', 'Write a demo message'),
          sendLabel: tr('إرسال', 'Send'), stopLabel: tr('إيقاف الرد', 'Stop')),
      ],
    );
  }
}
