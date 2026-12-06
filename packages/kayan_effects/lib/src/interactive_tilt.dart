import 'package:material_ui/material_ui.dart';

/// Adds bounded perspective to a card without changing its hit targets.
/// Pointer observation does not compete with scrolling or child gestures.
class KayanInteractiveTilt extends StatefulWidget {
  const KayanInteractiveTilt({
    super.key,
    required this.child,
    this.enabled = true,
    this.maxAngle = .10,
  });

  final Widget child;
  final bool enabled;
  final double maxAngle;

  @override
  State<KayanInteractiveTilt> createState() => _KayanInteractiveTiltState();
}

class _KayanInteractiveTiltState extends State<KayanInteractiveTilt> {
  Offset target = Offset.zero;
  int? pointer;

  bool get reduced =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduced) {
      target = Offset.zero;
      pointer = null;
    }
  }

  @override
  void didUpdateWidget(covariant KayanInteractiveTilt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled) {
      target = Offset.zero;
      pointer = null;
    }
  }

  void move(Offset position) {
    if (!widget.enabled || reduced) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final size = box.size;
    if (size.isEmpty || !size.isFinite || !position.isFinite) return;
    final next = Offset(
      (2 * position.dx / size.width - 1).clamp(-1.0, 1.0).toDouble(),
      (2 * position.dy / size.height - 1).clamp(-1.0, 1.0).toDouble(),
    );
    if (next != target) setState(() => target = next);
  }

  void reset() {
    if (target != Offset.zero) setState(() => target = Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled && !reduced;
    final angle = widget.maxAngle.isFinite
        ? widget.maxAngle.clamp(0.0, .20).toDouble()
        : 0.0;
    return MouseRegion(
      onHover: (event) {
        if (pointer == null) move(event.localPosition);
      },
      onExit: (_) {
        if (pointer == null) reset();
      },
      child: Listener(
        onPointerDown: (event) {
          if (!enabled || pointer != null) return;
          pointer = event.pointer;
          move(event.localPosition);
        },
        onPointerMove: (event) {
          if (event.pointer == pointer) move(event.localPosition);
        },
        onPointerUp: (event) {
          if (event.pointer != pointer) return;
          pointer = null;
          reset();
        },
        onPointerCancel: (event) {
          if (event.pointer != pointer) return;
          pointer = null;
          reset();
        },
        child: TweenAnimationBuilder<Offset>(
          tween: Tween<Offset>(end: enabled ? target : Offset.zero),
          duration: enabled ? const Duration(milliseconds: 160) : Duration.zero,
          curve: Curves.easeOutCubic,
          child: widget.child,
          builder: (context, value, child) => Transform(
            alignment: Alignment.center,
            transformHitTests: false,
            transform: Matrix4.identity()
              ..setEntry(3, 2, enabled ? .001 : 0)
              ..rotateX(-value.dy * angle)
              ..rotateY(value.dx * angle),
            child: child,
          ),
        ),
      ),
    );
  }
}
