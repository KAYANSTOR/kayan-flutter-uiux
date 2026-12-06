import 'package:material_ui/material_ui.dart';

/// A controlled chat composer. Host owns draft text, sending, cancellation
/// and attachment/voice permission workflows.
class KayanChatComposer extends StatelessWidget {
  const KayanChatComposer({
    super.key,
    required this.controller,
    required this.onSend,
    this.onStop,
    this.onAttach,
    this.onVoice,
    this.streaming = false,
    this.enabled = true,
    this.hint = 'اكتب رسالة',
    this.sendLabel = 'إرسال',
    this.stopLabel = 'إيقاف الرد',
    this.attachLabel = 'إرفاق',
    this.voiceLabel = 'الميكروفون',
  });

  final TextEditingController controller;
  final ValueChanged<String> onSend;
  final VoidCallback? onStop, onAttach, onVoice;
  final bool streaming, enabled;
  final String hint, sendLabel, stopLabel, attachLabel, voiceLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(hintText: hint,
                border: InputBorder.none, contentPadding: const EdgeInsets.all(12)),
            ),
            Row(children: [
              if (onAttach != null)
                IconButton(tooltip: attachLabel, onPressed: enabled ? onAttach : null,
                  icon: const Icon(Icons.add_circle_outline)),
              if (onVoice != null)
                IconButton(tooltip: voiceLabel, onPressed: enabled && !streaming ? onVoice : null,
                  icon: const Icon(Icons.mic_none)),
              const Spacer(),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) => IconButton.filled(
                  tooltip: streaming ? stopLabel : sendLabel,
                  onPressed: !enabled ? null : streaming ? onStop :
                    value.text.trim().isEmpty ? null : () {
                      final current = controller.text.trim();
                      if (current.isNotEmpty) onSend(current);
                    },
                  icon: Icon(streaming ? Icons.stop_rounded : Icons.arrow_upward),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
