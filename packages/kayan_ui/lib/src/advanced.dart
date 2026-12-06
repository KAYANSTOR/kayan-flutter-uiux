import 'package:material_ui/material_ui.dart';
import '../kayan_ui.dart' show KayanButton, KayanButtonKind, KayanCard;

/// An operation is invoked at most once until its Future settles.
/// The host owns error presentation and domain-level idempotency.
class KayanAsyncButton extends StatefulWidget {
  const KayanAsyncButton({super.key, required this.label, required this.action,
    required this.onError, this.icon, this.loadingLabel = 'جارٍ التنفيذ'});
  final String label, loadingLabel;
  final Future<void> Function()? action;
  final void Function(Object, StackTrace) onError;
  final IconData? icon;
  @override
  State<KayanAsyncButton> createState() => _KayanAsyncButtonState();
}
class _KayanAsyncButtonState extends State<KayanAsyncButton> {
  bool busy = false;
  Future<void> run() async {
    final action = widget.action;
    if (busy || action == null) return;
    setState(() => busy = true);
    try {
      await action();
    } catch (error, trace) {
      if (mounted) widget.onError(error, trace);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
  @override
  Widget build(BuildContext context) => KayanButton(
    label: widget.label, loadingLabel: widget.loadingLabel, icon: widget.icon,
    loading: busy, onPressed: widget.action == null ? null : run);
}

class KayanSkeleton extends StatelessWidget {
  const KayanSkeleton({super.key, required this.height, this.width, this.radius = 12});
  final double height, radius;
  final double? width;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: SizedBox(
    height: height, width: width,
    child: DecoratedBox(decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(radius)))));
}

class KayanMetricCard extends StatelessWidget {
  const KayanMetricCard({super.key, required this.title, required this.value,
    required this.icon, this.details});
  final String title, value;
  final IconData icon;
  final String? details;
  @override
  Widget build(BuildContext context) => KayanCard(child: Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8), Expanded(child: Text(title))]),
      const SizedBox(height: 12),
      Text(value, style: Theme.of(context).textTheme.headlineSmall),
      if (details != null) Text(details!, style: Theme.of(context).textTheme.bodySmall),
    ]));
}

/// Optional gesture shortcut with an equivalent explicit confirmation button.
class KayanSwipeConfirm extends StatefulWidget {
  const KayanSwipeConfirm({super.key, required this.label, required this.confirmLabel,
    required this.onConfirm, this.enabled = true});
  final String label, confirmLabel;
  final VoidCallback onConfirm;
  final bool enabled;
  @override
  State<KayanSwipeConfirm> createState() => _KayanSwipeConfirmState();
}
class _KayanSwipeConfirmState extends State<KayanSwipeConfirm> {
  double progress = 0;
  bool dragging = false;
  void reset() => setState(() { progress = 0; dragging = false; });
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LayoutBuilder(builder: (context, c) {
        final travel = c.maxWidth - 56;
        if (!travel.isFinite || travel <= 0) return const SizedBox.shrink();
        return ExcludeSemantics(child: GestureDetector(
          onHorizontalDragStart: !widget.enabled ? null : (_) => setState(() => dragging = true),
          onHorizontalDragUpdate: !widget.enabled ? null : (d) => setState(() {
            progress = (progress + (rtl ? -d.delta.dx : d.delta.dx) / travel).clamp(0, 1).toDouble();
          }),
          onHorizontalDragCancel: reset,
          onHorizontalDragEnd: !widget.enabled ? null : (_) {
            final confirmed = dragging && progress >= .9;
            reset();
            if (confirmed) widget.onConfirm();
          },
          child: Container(height: 56, decoration: BoxDecoration(
            color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(28)),
            child: Stack(alignment: Alignment.center, children: [
              Padding(padding: const EdgeInsets.symmetric(horizontal: 60),
                child: Text(widget.label, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center)),
              PositionedDirectional(start: progress * travel, top: 4,
                child: Container(width: 48, height: 48, decoration: BoxDecoration(
                  color: scheme.primary, shape: BoxShape.circle),
                  child: Icon(rtl ? Icons.chevron_left : Icons.chevron_right, color: scheme.onPrimary))),
            ]))));
      }),
      KayanButton(label: widget.confirmLabel, kind: KayanButtonKind.text,
        onPressed: widget.enabled ? widget.onConfirm : null),
    ]);
  }
}

class KayanAdaptiveGrid extends StatelessWidget {
  const KayanAdaptiveGrid({super.key, required this.children, this.minTileWidth = 240});
  final List<Widget> children;
  final double minTileWidth;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
    final width = c.maxWidth;
    if (!width.isFinite || width <= 0) return Column(children: children);
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final columns = (width / (minTileWidth.clamp(120, 800) * scale)).floor().clamp(1, 4).toInt();
    final tileWidth = (width - 12 * (columns - 1)) / columns;
    return Wrap(spacing: 12, runSpacing: 12, children: children.map(
      (child) => SizedBox(width: tileWidth, child: child)).toList());
  });
}

