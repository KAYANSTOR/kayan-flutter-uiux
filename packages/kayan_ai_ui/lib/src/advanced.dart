import 'package:material_ui/material_ui.dart';
import '../kayan_ai_ui.dart' show KayanToolCard;

/// Visualizes real normalized amplitude samples supplied by the host.
class KayanWaveform extends StatelessWidget {
  const KayanWaveform({super.key, required this.samples, required this.label, this.height = 52});
  final List<double> samples;
  final String label;
  final double height;
  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final recent = samples.length > 64 ? samples.sublist(samples.length - 64) : samples;
    return Semantics(label: label, child: SizedBox(height: height, width: double.infinity,
      child: RepaintBoundary(child: CustomPaint(
        painter: _WavePainter(reduced ? const [] : List<double>.of(recent),
          Theme.of(context).colorScheme.primary)))));
  }
}
class _WavePainter extends CustomPainter {
  _WavePainter(this.samples, this.color);
  final List<double> samples;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || !size.isFinite) return;
    final paint = Paint()..color = color..strokeCap = StrokeCap.round..strokeWidth = 2;
    if (samples.isEmpty) {
      canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), paint);
      return;
    }
    final step = size.width / samples.length;
    paint.strokeWidth = (step * .5).clamp(1, 4).toDouble();
    for (var i = 0; i < samples.length; i++) {
      final v = samples[i].isFinite ? samples[i].abs().clamp(0, 1).toDouble() : 0.0;
      final half = 1 + v * (size.height / 2 - 1).clamp(0, size.height).toDouble();
      final x = (i + .5) * step;
      canvas.drawLine(Offset(x, size.height / 2 - half), Offset(x, size.height / 2 + half), paint);
    }
  }
  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => true;
}

@immutable
class KayanAgentEvent {
  const KayanAgentEvent({required this.id, required this.title, required this.status, this.details});
  final String id, title, status;
  final String? details;
}

/// Parent provides ordered, deduplicated, sanitized authoritative events.
class KayanAgentActivity extends StatelessWidget {
  const KayanAgentActivity({super.key, required this.events, required this.emptyLabel});
  final List<KayanAgentEvent> events;
  final String emptyLabel;
  @override
  Widget build(BuildContext context) => events.isEmpty ? Text(emptyLabel) :
    ListView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      itemCount: events.length, itemBuilder: (context, index) {
        final e = events[index];
        return KayanToolCard(key: ValueKey(e.id), title: e.title, status: e.status, details: e.details);
      });
}

