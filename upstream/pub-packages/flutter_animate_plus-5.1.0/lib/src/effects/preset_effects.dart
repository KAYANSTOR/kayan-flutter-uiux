import 'package:flutter/widgets.dart';

import '../../flutter_animate.dart';

// Declarative equivalents of existing extension presets. Axis constructors
// compute Offset values at construction time; their rendering stays in the
// original effect implementation.

/// Declarative equivalent of .fadeIn().
class FadeInEffect extends FadeEffect {
  const FadeInEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
  }) : super(begin: begin ?? 0, end: 1);
}

/// Declarative equivalent of .fadeOut().
class FadeOutEffect extends FadeEffect {
  const FadeOutEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
  }) : super(begin: begin ?? 1, end: 0);
}

/// Declarative equivalent of .blurX().
class BlurXEffect extends BlurEffect {
  BlurXEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
  }) : super(
         begin: Offset(begin ?? 0, 0),
         end: Offset(end ?? (begin == null ? 4 : 0), 0),
       );
}

/// Declarative equivalent of .blurY().
class BlurYEffect extends BlurEffect {
  BlurYEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
  }) : super(
         begin: Offset(0, begin ?? 0),
         end: Offset(0, end ?? (begin == null ? 4 : 0)),
       );
}

/// Declarative equivalent of .blurXY().
class BlurXYEffect extends BlurEffect {
  BlurXYEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
  }) : super(
         begin: Offset(begin ?? 0, begin ?? 0),
         end: Offset(
           end ?? (begin == null ? 4 : 0),
           end ?? (begin == null ? 4 : 0),
         ),
       );
}

/// Declarative equivalent of .scaleX().
class ScaleXEffect extends ScaleEffect {
  ScaleXEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
    super.alignment,
    super.transformHitTests,
    super.filterQuality,
  }) : super(
         begin: Offset(begin ?? (end == null ? 0 : 1), 1),
         end: Offset(end ?? 1, 1),
       );
}

/// Declarative equivalent of .scaleY().
class ScaleYEffect extends ScaleEffect {
  ScaleYEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
    super.alignment,
    super.transformHitTests,
    super.filterQuality,
  }) : super(
         begin: Offset(1, begin ?? (end == null ? 0 : 1)),
         end: Offset(1, end ?? 1),
       );
}

/// Declarative equivalent of .scaleXY().
class ScaleXYEffect extends ScaleEffect {
  ScaleXYEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
    super.alignment,
    super.transformHitTests,
    super.filterQuality,
  }) : super(
         begin: Offset(
           begin ?? (end == null ? 0 : 1),
           begin ?? (end == null ? 0 : 1),
         ),
         end: Offset(end ?? 1, end ?? 1),
       );
}

/// Declarative equivalent of .moveX().
class MoveXEffect extends MoveEffect {
  MoveXEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
    super.transformHitTests,
  }) : super(
         begin: Offset(begin ?? (end == null ? -16 : 0), 0),
         end: Offset(end ?? 0, 0),
       );
}

/// Declarative equivalent of .moveY().
class MoveYEffect extends MoveEffect {
  MoveYEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
    super.transformHitTests,
  }) : super(
         begin: Offset(0, begin ?? (end == null ? -16 : 0)),
         end: Offset(0, end ?? 0),
       );
}

/// Declarative equivalent of .slideX().
class SlideXEffect extends SlideEffect {
  SlideXEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
  }) : super(
         begin: Offset(begin ?? (end == null ? -0.5 : 0), 0),
         end: Offset(end ?? 0, 0),
       );
}

/// Declarative equivalent of .slideY().
class SlideYEffect extends SlideEffect {
  SlideYEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
  }) : super(
         begin: Offset(0, begin ?? (end == null ? -0.5 : 0)),
         end: Offset(0, end ?? 0),
       );
}

/// Declarative equivalent of .flipH().
class FlipHEffect extends FlipEffect {
  const FlipHEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    super.begin,
    super.end,
    super.alignment,
    super.perspective,
  }) : super(direction: Axis.horizontal);
}

/// Declarative equivalent of .flipV().
class FlipVEffect extends FlipEffect {
  const FlipVEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    super.begin,
    super.end,
    super.alignment,
    super.perspective,
  }) : super(direction: Axis.vertical);
}

/// Declarative equivalent of .shakeX().
class ShakeXEffect extends ShakeEffect {
  ShakeXEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    super.hz,
    double? amount,
  }) : super(offset: Offset(amount ?? ShakeEffect.defaultMove, 0), rotation: 0);
}

/// Declarative equivalent of .shakeY().
class ShakeYEffect extends ShakeEffect {
  ShakeYEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    super.hz,
    double? amount,
  }) : super(offset: Offset(0, amount ?? ShakeEffect.defaultMove), rotation: 0);
}

/// Declarative equivalent of .desaturate().
class DesaturateEffect extends SaturateEffect {
  const DesaturateEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
  }) : super(begin: begin ?? 1, end: end ?? 0);
}

/// Declarative equivalent of .untint().
class UntintEffect extends TintEffect {
  const UntintEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double? begin,
    double? end,
    super.color,
  }) : super(begin: begin ?? 1, end: end ?? 0);
}

/// Declarative equivalent of .show().
class ShowEffect extends VisibilityEffect {
  const ShowEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    super.maintain,
  }) : super(end: true);
}

/// Declarative equivalent of .hide().
class HideEffect extends VisibilityEffect {
  const HideEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    super.maintain,
  }) : super(end: false);
}

/// Declarative equivalent of .width().
class WidthEffect extends SizeEffect {
  WidthEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double begin = 0,
    required double end,
  }) : super(begin: Offset(begin, 0), end: Offset(end, 0), height: false);
}

/// Declarative equivalent of .height().
class HeightEffect extends SizeEffect {
  HeightEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double begin = 0,
    required double end,
  }) : super(begin: Offset(0, begin), end: Offset(0, end), width: false);
}

/// Declarative equivalent of .widthPct().
class WidthPctEffect extends FractionalSizeEffect {
  WidthPctEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double begin = 0,
    required double end,
    super.alignment,
  }) : super(begin: Offset(begin, 0), end: Offset(end, 0), height: false);
}

/// Declarative equivalent of .heightPct().
class HeightPctEffect extends FractionalSizeEffect {
  HeightPctEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double begin = 0,
    required double end,
    super.alignment,
  }) : super(begin: Offset(0, begin), end: Offset(0, end), width: false);
}

/// Declarative equivalent of .sizePct().
class SizePctEffect extends FractionalSizeEffect {
  const SizePctEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    super.begin,
    required super.end,
    super.alignment,
  }) : super();
}

// A composed preset is one timeline entry. Each constituent renders with that
// same entry, preserving inherited delay, duration, curve and reverseCurve.
abstract class _ComposedPresetEffect extends Effect<void> {
  const _ComposedPresetEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
  });
  List<Effect> get _effects;

  @override
  Widget build(
    BuildContext context,
    Widget child,
    AnimationController controller,
    EffectEntry entry,
  ) {
    for (final effect in _effects) {
      child = effect.build(context, child, controller, entry);
    }
    return child;
  }
}

/// Slides from Offset(0, distance) to zero.
/// [distance] is measured in multiples of the child's size (default 1).
class SlideInUpEffect extends SlideEffect {
  SlideInUpEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double distance = 1,
  }) : assert(distance >= 0 && distance.isFinite),
       super(begin: Offset(0, distance), end: Offset.zero);
}

/// Slides from Offset(0, -distance) to zero.
/// [distance] is measured in multiples of the child's size (default 1).
class SlideInDownEffect extends SlideEffect {
  SlideInDownEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double distance = 1,
  }) : assert(distance >= 0 && distance.isFinite),
       super(begin: Offset(0, -distance), end: Offset.zero);
}

/// Slides from Offset(-distance, 0) to zero.
/// [distance] is measured in multiples of the child's size (default 1).
class SlideInLeftEffect extends SlideEffect {
  SlideInLeftEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double distance = 1,
  }) : assert(distance >= 0 && distance.isFinite),
       super(begin: Offset(-distance, 0), end: Offset.zero);
}

/// Slides from Offset(distance, 0) to zero.
/// [distance] is measured in multiples of the child's size (default 1).
class SlideInRightEffect extends SlideEffect {
  SlideInRightEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double distance = 1,
  }) : assert(distance >= 0 && distance.isFinite),
       super(begin: Offset(distance, 0), end: Offset.zero);
}

/// Slides from zero to Offset(0, -distance).
/// [distance] is measured in multiples of the child's size (default 1).
class SlideOutUpEffect extends SlideEffect {
  SlideOutUpEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double distance = 1,
  }) : assert(distance >= 0 && distance.isFinite),
       super(begin: Offset.zero, end: Offset(0, -distance));
}

/// Slides from zero to Offset(0, distance).
/// [distance] is measured in multiples of the child's size (default 1).
class SlideOutDownEffect extends SlideEffect {
  SlideOutDownEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double distance = 1,
  }) : assert(distance >= 0 && distance.isFinite),
       super(begin: Offset.zero, end: Offset(0, distance));
}

/// Slides from zero to Offset(-distance, 0).
/// [distance] is measured in multiples of the child's size (default 1).
class SlideOutLeftEffect extends SlideEffect {
  SlideOutLeftEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double distance = 1,
  }) : assert(distance >= 0 && distance.isFinite),
       super(begin: Offset.zero, end: Offset(-distance, 0));
}

/// Slides from zero to Offset(distance, 0).
/// [distance] is measured in multiples of the child's size (default 1).
class SlideOutRightEffect extends SlideEffect {
  SlideOutRightEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    double distance = 1,
  }) : assert(distance >= 0 && distance.isFinite),
       super(begin: Offset.zero, end: Offset(distance, 0));
}

/// Combines [FadeInEffect] and [SlideInUpEffect] on one timeline.
/// [distance] defaults to one quarter of the child's size.
class FadeInUpEffect extends _ComposedPresetEffect {
  const FadeInUpEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.distance = .25,
  }) : assert(distance >= 0);
  final double distance;
  @override
  List<Effect> get _effects => [
    const FadeInEffect(),
    SlideInUpEffect(distance: distance),
  ];
}

/// Combines [FadeInEffect] and [SlideInDownEffect] on one timeline.
/// [distance] defaults to one quarter of the child's size.
class FadeInDownEffect extends _ComposedPresetEffect {
  const FadeInDownEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.distance = .25,
  }) : assert(distance >= 0);
  final double distance;
  @override
  List<Effect> get _effects => [
    const FadeInEffect(),
    SlideInDownEffect(distance: distance),
  ];
}

/// Combines [FadeInEffect] and [SlideInLeftEffect] on one timeline.
/// [distance] defaults to one quarter of the child's size.
class FadeInLeftEffect extends _ComposedPresetEffect {
  const FadeInLeftEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.distance = .25,
  }) : assert(distance >= 0);
  final double distance;
  @override
  List<Effect> get _effects => [
    const FadeInEffect(),
    SlideInLeftEffect(distance: distance),
  ];
}

/// Combines [FadeInEffect] and [SlideInRightEffect] on one timeline.
/// [distance] defaults to one quarter of the child's size.
class FadeInRightEffect extends _ComposedPresetEffect {
  const FadeInRightEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.distance = .25,
  }) : assert(distance >= 0);
  final double distance;
  @override
  List<Effect> get _effects => [
    const FadeInEffect(),
    SlideInRightEffect(distance: distance),
  ];
}

/// Combines [FadeOutEffect] and [SlideOutUpEffect] on one timeline.
/// [distance] defaults to one quarter of the child's size.
class FadeOutUpEffect extends _ComposedPresetEffect {
  const FadeOutUpEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.distance = .25,
  }) : assert(distance >= 0);
  final double distance;
  @override
  List<Effect> get _effects => [
    const FadeOutEffect(),
    SlideOutUpEffect(distance: distance),
  ];
}

/// Combines [FadeOutEffect] and [SlideOutDownEffect] on one timeline.
/// [distance] defaults to one quarter of the child's size.
class FadeOutDownEffect extends _ComposedPresetEffect {
  const FadeOutDownEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.distance = .25,
  }) : assert(distance >= 0);
  final double distance;
  @override
  List<Effect> get _effects => [
    const FadeOutEffect(),
    SlideOutDownEffect(distance: distance),
  ];
}

/// Combines [FadeOutEffect] and [SlideOutLeftEffect] on one timeline.
/// [distance] defaults to one quarter of the child's size.
class FadeOutLeftEffect extends _ComposedPresetEffect {
  const FadeOutLeftEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.distance = .25,
  }) : assert(distance >= 0);
  final double distance;
  @override
  List<Effect> get _effects => [
    const FadeOutEffect(),
    SlideOutLeftEffect(distance: distance),
  ];
}

/// Combines [FadeOutEffect] and [SlideOutRightEffect] on one timeline.
/// [distance] defaults to one quarter of the child's size.
class FadeOutRightEffect extends _ComposedPresetEffect {
  const FadeOutRightEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.distance = .25,
  }) : assert(distance >= 0);
  final double distance;
  @override
  List<Effect> get _effects => [
    const FadeOutEffect(),
    SlideOutRightEffect(distance: distance),
  ];
}

/// Fades in while rotating around the X axis by a quarter turn.
/// Delegates to [FadeInEffect] and [FlipEffect].
class FlipInXEffect extends _ComposedPresetEffect {
  const FlipInXEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.alignment = Alignment.center,
    this.perspective = 1,
  });
  final Alignment alignment;
  final double perspective;
  @override
  List<Effect> get _effects => [
    const FadeInEffect(),
    FlipEffect(
      begin: -0.5,
      end: 0,
      direction: Axis.vertical,
      alignment: alignment,
      perspective: perspective,
    ),
  ];
}

/// Fades in while rotating around the Y axis by a quarter turn.
/// Delegates to [FadeInEffect] and [FlipEffect].
class FlipInYEffect extends _ComposedPresetEffect {
  const FlipInYEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.alignment = Alignment.center,
    this.perspective = 1,
  });
  final Alignment alignment;
  final double perspective;
  @override
  List<Effect> get _effects => [
    const FadeInEffect(),
    FlipEffect(
      begin: -0.5,
      end: 0,
      direction: Axis.horizontal,
      alignment: alignment,
      perspective: perspective,
    ),
  ];
}

/// Fades out while rotating around the X axis by a quarter turn.
/// Delegates to [FadeOutEffect] and [FlipEffect].
class FlipOutXEffect extends _ComposedPresetEffect {
  const FlipOutXEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.alignment = Alignment.center,
    this.perspective = 1,
  });
  final Alignment alignment;
  final double perspective;
  @override
  List<Effect> get _effects => [
    const FadeOutEffect(),
    FlipEffect(
      begin: 0,
      end: 0.5,
      direction: Axis.vertical,
      alignment: alignment,
      perspective: perspective,
    ),
  ];
}

/// Fades out while rotating around the Y axis by a quarter turn.
/// Delegates to [FadeOutEffect] and [FlipEffect].
class FlipOutYEffect extends _ComposedPresetEffect {
  const FlipOutYEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.alignment = Alignment.center,
    this.perspective = 1,
  });
  final Alignment alignment;
  final double perspective;
  @override
  List<Effect> get _effects => [
    const FadeOutEffect(),
    FlipEffect(
      begin: 0,
      end: 0.5,
      direction: Axis.horizontal,
      alignment: alignment,
      perspective: perspective,
    ),
  ];
}

/// Fades in while scaling from [scale] to 1.
/// Delegates rendering to [FadeInEffect] and [ScaleEffect].
class ZoomInEffect extends _ComposedPresetEffect {
  const ZoomInEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.scale = .3,
    this.alignment = Alignment.center,
  }) : assert(scale >= 0);
  final double scale;
  final Alignment alignment;
  @override
  List<Effect> get _effects => [
    const FadeInEffect(),
    ScaleEffect(
      begin: Offset(scale, scale),
      end: Offset(1, 1),
      alignment: alignment,
    ),
  ];
}

/// Fades out while scaling from 1 to [scale].
/// Delegates rendering to [FadeOutEffect] and [ScaleEffect].
class ZoomOutEffect extends _ComposedPresetEffect {
  const ZoomOutEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    this.scale = .3,
    this.alignment = Alignment.center,
  }) : assert(scale >= 0);
  final double scale;
  final Alignment alignment;
  @override
  List<Effect> get _effects => [
    const FadeOutEffect(),
    ScaleEffect(
      begin: Offset(1, 1),
      end: Offset(scale, scale),
      alignment: alignment,
    ),
  ];
}

/// Fades in while scaling from [scale] to 1.
/// Uses a bounce curve by default. Delegates rendering to [FadeInEffect] and [ScaleEffect].
class BounceInEffect extends _ComposedPresetEffect {
  const BounceInEffect({
    super.delay,
    super.duration,
    Curve? curve,
    super.reverseCurve,
    this.scale = .3,
    this.alignment = Alignment.center,
  }) : assert(scale >= 0),
       super(curve: curve ?? Curves.bounceOut);
  final double scale;
  final Alignment alignment;
  @override
  List<Effect> get _effects => [
    const FadeInEffect(),
    ScaleEffect(
      begin: Offset(scale, scale),
      end: Offset(1, 1),
      alignment: alignment,
    ),
  ];
}

/// Fades out while scaling from 1 to [scale].
/// Uses a bounce curve by default. Delegates rendering to [FadeOutEffect] and [ScaleEffect].
class BounceOutEffect extends _ComposedPresetEffect {
  const BounceOutEffect({
    super.delay,
    super.duration,
    Curve? curve,
    super.reverseCurve,
    this.scale = .3,
    this.alignment = Alignment.center,
  }) : assert(scale >= 0),
       super(curve: curve ?? Curves.bounceIn);
  final double scale;
  final Alignment alignment;
  @override
  List<Effect> get _effects => [
    const FadeOutEffect(),
    ScaleEffect(
      begin: Offset(1, 1),
      end: Offset(scale, scale),
      alignment: alignment,
    ),
  ];
}

/// Named entrance and exit presets, also usable as declarative effect classes.
extension PresetEffectExtensions<T extends AnimateManager<T>> on T {
  /// Adds [SlideInUpEffect].
  T slideInUp({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = 1,
  }) => addEffect(
    SlideInUpEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [SlideInDownEffect].
  T slideInDown({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = 1,
  }) => addEffect(
    SlideInDownEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [SlideInLeftEffect].
  T slideInLeft({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = 1,
  }) => addEffect(
    SlideInLeftEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [SlideInRightEffect].
  T slideInRight({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = 1,
  }) => addEffect(
    SlideInRightEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [SlideOutUpEffect].
  T slideOutUp({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = 1,
  }) => addEffect(
    SlideOutUpEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [SlideOutDownEffect].
  T slideOutDown({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = 1,
  }) => addEffect(
    SlideOutDownEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [SlideOutLeftEffect].
  T slideOutLeft({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = 1,
  }) => addEffect(
    SlideOutLeftEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [SlideOutRightEffect].
  T slideOutRight({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = 1,
  }) => addEffect(
    SlideOutRightEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [FadeInUpEffect].
  T fadeInUp({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = .25,
  }) => addEffect(
    FadeInUpEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [FadeInDownEffect].
  T fadeInDown({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = .25,
  }) => addEffect(
    FadeInDownEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [FadeInLeftEffect].
  T fadeInLeft({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = .25,
  }) => addEffect(
    FadeInLeftEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [FadeInRightEffect].
  T fadeInRight({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = .25,
  }) => addEffect(
    FadeInRightEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [FadeOutUpEffect].
  T fadeOutUp({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = .25,
  }) => addEffect(
    FadeOutUpEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [FadeOutDownEffect].
  T fadeOutDown({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = .25,
  }) => addEffect(
    FadeOutDownEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [FadeOutLeftEffect].
  T fadeOutLeft({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = .25,
  }) => addEffect(
    FadeOutLeftEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [FadeOutRightEffect].
  T fadeOutRight({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double distance = .25,
  }) => addEffect(
    FadeOutRightEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      distance: distance,
    ),
  );

  /// Adds [FlipInXEffect].
  T flipInX({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    Alignment alignment = Alignment.center,
    double perspective = 1,
  }) => addEffect(
    FlipInXEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      alignment: alignment,
      perspective: perspective,
    ),
  );

  /// Adds [FlipInYEffect].
  T flipInY({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    Alignment alignment = Alignment.center,
    double perspective = 1,
  }) => addEffect(
    FlipInYEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      alignment: alignment,
      perspective: perspective,
    ),
  );

  /// Adds [FlipOutXEffect].
  T flipOutX({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    Alignment alignment = Alignment.center,
    double perspective = 1,
  }) => addEffect(
    FlipOutXEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      alignment: alignment,
      perspective: perspective,
    ),
  );

  /// Adds [FlipOutYEffect].
  T flipOutY({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    Alignment alignment = Alignment.center,
    double perspective = 1,
  }) => addEffect(
    FlipOutYEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      alignment: alignment,
      perspective: perspective,
    ),
  );

  /// Adds [ZoomInEffect].
  T zoomIn({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double scale = .3,
    Alignment alignment = Alignment.center,
  }) => addEffect(
    ZoomInEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      scale: scale,
      alignment: alignment,
    ),
  );

  /// Adds [ZoomOutEffect].
  T zoomOut({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double scale = .3,
    Alignment alignment = Alignment.center,
  }) => addEffect(
    ZoomOutEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      scale: scale,
      alignment: alignment,
    ),
  );

  /// Adds [BounceInEffect].
  T bounceIn({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double scale = .3,
    Alignment alignment = Alignment.center,
  }) => addEffect(
    BounceInEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      scale: scale,
      alignment: alignment,
    ),
  );

  /// Adds [BounceOutEffect].
  T bounceOut({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double scale = .3,
    Alignment alignment = Alignment.center,
  }) => addEffect(
    BounceOutEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      scale: scale,
      alignment: alignment,
    ),
  );
}
