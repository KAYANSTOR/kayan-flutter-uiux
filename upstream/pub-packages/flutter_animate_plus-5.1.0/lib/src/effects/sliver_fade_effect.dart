import 'package:flutter/widgets.dart';

import '../../flutter_animate.dart';

/// Animates the opacity of a sliver via [SliverFadeTransition].
///
/// Defaults to `begin=0, end=1`, matching [FadeEffect]. The child must produce
/// a sliver, such as SliverList or SliverGrid, inside a viewport. This effect
/// preserves scroll geometry and can be composed with other sliver effects;
/// ordinary box effects such as [FadeEffect] are not sliver wrappers.
///
/// Zero opacity does not disable hit testing. Use SliverIgnorePointer when
/// invisible content must not receive input. Hidden content is excluded from
/// semantics unless [alwaysIncludeSemantics] is true.
@immutable
class SliverFadeEffect extends Effect<double> {
  static const double neutralValue = FadeEffect.neutralValue;
  static const double defaultValue = FadeEffect.defaultValue;

  const SliverFadeEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
    this.alwaysIncludeSemantics = false,
  }) : super(
         begin: begin ?? (end == null ? defaultValue : neutralValue),
         end: end ?? neutralValue,
       );

  /// Keeps semantic information present even when opacity is zero.
  final bool alwaysIncludeSemantics;

  @override
  Widget build(
    BuildContext context,
    Widget child,
    AnimationController controller,
    EffectEntry entry,
  ) => SliverFadeTransition(
    opacity: buildAnimation(controller, entry),
    alwaysIncludeSemantics: alwaysIncludeSemantics,
    sliver: child,
  );
}

/// Adds [SliverFadeEffect] to a sliver animation or a list of slivers.
extension SliverFadeEffectExtensions<T extends AnimateManager<T>> on T {
  /// Animates a sliver's opacity without changing its scroll geometry.
  ///
  /// This requires a sliver child; use [FadeEffectExtensions.fade] for boxes.
  T sliverFade({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double? begin,
    double? end,
    bool alwaysIncludeSemantics = false,
  }) => addEffect(
    SliverFadeEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      begin: begin,
      end: end,
      alwaysIncludeSemantics: alwaysIncludeSemantics,
    ),
  );
}
