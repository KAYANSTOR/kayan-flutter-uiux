import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';
import '../kayan_motion.dart' show KayanMotion;

/// Animates a normalized value with a damped spring; reduced motion snaps.
class KayanSpringValue extends StatefulWidget {
  const KayanSpringValue({super.key, required this.value, required this.builder});
  final double value;
  final Widget Function(BuildContext, double) builder;
  @override
  State<KayanSpringValue> createState() => _KayanSpringValueState();
}
class _KayanSpringValueState extends State<KayanSpringValue> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController.unbounded(
    vsync: this, value: widget.value.clamp(0, 1).toDouble());
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (KayanMotion.reduced(context)) {
      controller.stop();
      controller.value = widget.value.clamp(0, 1).toDouble();
    }
  }
  @override
  void didUpdateWidget(covariant KayanSpringValue oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == oldWidget.value) return;
    final target = widget.value.clamp(0, 1).toDouble();
    if (KayanMotion.reduced(context)) {
      controller.stop();
      controller.value = target;
    } else {
      controller.animateWith(SpringSimulation(KayanMotion.spring,
        controller.value, target, controller.velocity));
    }
  }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AnimatedBuilder(animation: controller,
    builder: (context, _) => widget.builder(context, controller.value.clamp(0, 1).toDouble()));
}

class KayanMorph extends StatelessWidget {
  const KayanMorph({super.key, required this.child, this.alignment = AlignmentDirectional.centerStart});
  final Widget child;
  final AlignmentGeometry alignment;
  @override
  Widget build(BuildContext context) => AnimatedSize(
    alignment: alignment, duration: KayanMotion.duration(context, KayanMotion.standard),
    curve: KayanMotion.curve, child: AnimatedSwitcher(
      duration: KayanMotion.duration(context, KayanMotion.fast), child: child));
}

/// Staggered entry driven by the host's controller; no ticker per child.
class KayanStagger extends StatelessWidget {
  const KayanStagger({super.key, required this.progress, required this.index,
    required this.count, required this.child});
  final Animation<double> progress;
  final int index, count;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (KayanMotion.reduced(context) || count <= 1) return child;
    final start = .5 * (index.clamp(0, count - 1) / (count - 1));
    final phase = progress.drive(CurveTween(curve: Interval(start, start + .5, curve: Curves.easeOut)));
    return FadeTransition(opacity: phase, child: SlideTransition(
      position: Tween(begin: const Offset(0, .05), end: Offset.zero).animate(phase), child: child));
  }
}

class KayanMagnetic extends StatefulWidget {
  const KayanMagnetic({super.key, required this.child, this.maxOffset = 6});
  final Widget child;
  final double maxOffset;
  @override
  State<KayanMagnetic> createState() => _KayanMagneticState();
}
class _KayanMagneticState extends State<KayanMagnetic> {
  Offset offset = Offset.zero;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final reduced = KayanMotion.reduced(context);
    return MouseRegion(onExit: (_) => setState(() => offset = Offset.zero),
      onHover: (event) {
        if (reduced || !constraints.hasBoundedWidth || !constraints.hasBoundedHeight) return;
        final limit = widget.maxOffset.clamp(0, 12).toDouble();
        final dx = ((event.localPosition.dx / constraints.maxWidth) - .5) * 2;
        final dy = ((event.localPosition.dy / constraints.maxHeight) - .5) * 2;
        if (dx.isFinite && dy.isFinite) {
          setState(() => offset = Offset(
            dx.clamp(-1, 1).toDouble() * limit, dy.clamp(-1, 1).toDouble() * limit));
        }
      }, child: Transform.translate(offset: reduced ? Offset.zero : offset,
        transformHitTests: false, child: widget.child));
  });
}

