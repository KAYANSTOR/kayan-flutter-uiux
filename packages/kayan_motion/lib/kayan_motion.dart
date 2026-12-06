library;
export 'src/advanced.dart';
export 'src/rive_asset.dart';
export 'src/lottie_asset.dart';
import 'package:material_ui/material_ui.dart';

abstract final class KayanMotion {
  static const fast = Duration(milliseconds: 140);
  static const standard = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 360);
  static const curve = Curves.easeOutCubic;
  static bool reduced(BuildContext context) => MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  static Duration duration(BuildContext context, Duration normal) => reduced(context) ? Duration.zero : normal;
  static const spring = SpringDescription(mass: 1, stiffness: 320, damping: 30);
}

class KayanPress extends StatefulWidget {
  const KayanPress({super.key, required this.child, required this.onTap, required this.label});
  final Widget child;
  final VoidCallback? onTap;
  final String label;
  @override
  State<KayanPress> createState() => _KayanPressState();
}
class _KayanPressState extends State<KayanPress> {
  bool pressed = false;
  @override
  void didUpdateWidget(covariant KayanPress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onTap == null) pressed = false;
  }
  @override
  Widget build(BuildContext context) => Semantics(label: widget.label, button: true,
    enabled: widget.onTap != null, child: AnimatedScale(
      scale: pressed && !KayanMotion.reduced(context) ? .96 : 1,
      duration: KayanMotion.duration(context, KayanMotion.fast),
      curve: KayanMotion.curve,
      child: Material(type: MaterialType.transparency, child: InkWell(
        onTap: widget.onTap,
        onHighlightChanged: (v) => setState(() => pressed = v),
        child: ConstrainedBox(constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: widget.child)))));
}

class KayanReveal extends StatelessWidget {
  const KayanReveal({super.key, required this.child, this.visible = true});
  final Widget child;
  final bool visible;
  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: KayanMotion.duration(context, KayanMotion.standard),
    transitionBuilder: (child, animation) => FadeTransition(opacity: animation,
      child: SlideTransition(position: Tween(begin: const Offset(0, .06), end: Offset.zero)
        .animate(animation), child: child)),
    child: visible ? KeyedSubtree(key: const ValueKey(true), child: child)
      : const SizedBox.shrink(key: ValueKey(false)));
}

Route<T> kayanRoute<T>(BuildContext context, WidgetBuilder builder) => PageRouteBuilder<T>(
  pageBuilder: (context, _, __) => builder(context),
  transitionDuration: KayanMotion.duration(context, KayanMotion.standard),
  reverseTransitionDuration: KayanMotion.duration(context, KayanMotion.fast),
  transitionsBuilder: (context, animation, _, child) => FadeTransition(opacity: animation,
    child: SlideTransition(position: Tween(begin: const Offset(0, .04), end: Offset.zero)
      .chain(CurveTween(curve: KayanMotion.curve)).animate(animation), child: child)));

