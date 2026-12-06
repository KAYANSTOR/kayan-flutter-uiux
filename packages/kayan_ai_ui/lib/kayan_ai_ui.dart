library;
export 'src/advanced.dart';
export 'src/streaming_markdown.dart';
export 'src/chat_composer.dart';
export 'src/voice_controls.dart';
export 'src/voice_recorder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kayan_motion/kayan_motion.dart';
import 'package:kayan_ui/kayan_ui.dart';

enum KayanAgentState { idle, thinking, writing, listening, success, error }

class KayanAgentOrb extends StatelessWidget {
  const KayanAgentOrb({super.key, required this.state, required this.label, this.onTap});
  final KayanAgentState state;
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (state) {
      KayanAgentState.error => scheme.error,
      KayanAgentState.success => scheme.tertiary,
      KayanAgentState.idle => scheme.secondary,
      _ => scheme.primary,
    };
    final icon = switch (state) {
      KayanAgentState.thinking => Icons.auto_awesome,
      KayanAgentState.writing => Icons.edit_note,
      KayanAgentState.listening => Icons.mic,
      KayanAgentState.success => Icons.check,
      KayanAgentState.error => Icons.error_outline,
      _ => Icons.chat_bubble_outline,
    };
    return Semantics(label: label, liveRegion: true, child: KayanPress(label: label, onTap: onTap,
      child: AnimatedContainer(duration: KayanMotion.duration(context, KayanMotion.standard),
        width: 64, height: 64, decoration: BoxDecoration(shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color.withValues(alpha: .65), color])),
        child: Icon(icon, color: scheme.onPrimary))));
  }
}

class KayanStreamingText extends StatelessWidget {
  const KayanStreamingText({super.key, required this.text, this.streaming = false, this.statusLabel = 'جارٍ الكتابة'});
  final String text, statusLabel;
  final bool streaming;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start,
    children: [SelectableText(text), if (streaming) Semantics(
      label: statusLabel, child: const ExcludeSemantics(child: SizedBox(width: 28,
        child: LinearProgressIndicator())))]);
}

class KayanToolCard extends StatelessWidget {
  const KayanToolCard({super.key, required this.title, required this.status, this.details});
  final String title, status;
  final String? details;
  @override
  Widget build(BuildContext context) => KayanCard(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Icon(Icons.build_outlined), const SizedBox(width: 8),
        Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium))]),
      Text(status), if (details != null) Text(details!),
    ]));
}

/// Place as the direct child of a bounded Stack; position is clamped to the viewport.
class KayanFloatingAssistant extends StatefulWidget {
  const KayanFloatingAssistant({super.key, required this.state, required this.label, required this.onTap});
  final KayanAgentState state;
  final String label;
  final VoidCallback onTap;
  @override
  State<KayanFloatingAssistant> createState() => _KayanFloatingAssistantState();
}
class _KayanFloatingAssistantState extends State<KayanFloatingAssistant> {
  Offset? position;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
    final maxX = (c.maxWidth - 64).clamp(0, double.infinity).toDouble();
    final maxY = (c.maxHeight - 64).clamp(0, double.infinity).toDouble();
    Offset clamp(Offset p) => Offset(p.dx.clamp(0, maxX).toDouble(), p.dy.clamp(0, maxY).toDouble());
    final p = clamp(position ?? Offset(maxX, maxY * .8));
    return Stack(children: [Positioned(left: p.dx, top: p.dy,
      child: GestureDetector(onPanUpdate: (d) => setState(() => position = clamp(p + d.delta)),
        child: KayanAgentOrb(state: widget.state, label: widget.label, onTap: widget.onTap)))]);
  });
}


