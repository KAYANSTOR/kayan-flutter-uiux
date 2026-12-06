import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../flutter_animate.dart';

/// Animates layout dimensions in pixels using [SizedBox].
///
/// Unlike [ScaleEffect], this changes layout, not just painting. Parent
/// constraints still apply. The destination is explicit; disabled axes retain
/// their child's natural size. Curve overshoot below zero is clamped to zero.
@immutable
class SizeEffect extends Effect<Offset> {
  const SizeEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    Offset begin = Offset.zero,
    required Offset end,
    this.width = true,
    this.height = true,
  }) : super(begin: begin, end: end);

  void _validateDimensions() {
    for (final endpoint in [begin!, end!]) {
      if (!endpoint.dx.isFinite ||
          !endpoint.dy.isFinite ||
          endpoint.dx < 0 ||
          endpoint.dy < 0) {
        throw ArgumentError.value(
          endpoint,
          'size endpoint',
          'Dimensions must be finite and non-negative.',
        );
      }
    }
  }

  /// Whether to animate width. When false the width is unconstrained here.
  final bool width;

  /// Whether to animate height. When false the height is unconstrained here.
  final bool height;

  @override
  Widget build(
    BuildContext context,
    Widget child,
    AnimationController controller,
    EffectEntry entry,
  ) {
    _validateDimensions();
    final animation = buildAnimation(controller, entry);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (_, child) => SizedBox(
        width: width ? math.max(0, animation.value.dx) : null,
        height: height ? math.max(0, animation.value.dy) : null,
        child: child,
      ),
    );
  }
}

/// Animates factors of the available layout size with [FractionallySizedBox].
///
/// The parent must provide bounded constraints in each animated axis. Factors
/// greater than one are allowed and may overflow; clipping is caller-controlled.
@immutable
class FractionalSizeEffect extends SizeEffect {
  const FractionalSizeEffect({
    super.delay,
    super.duration,
    super.curve,
    super.reverseCurve,
    super.begin,
    required super.end,
    super.width,
    super.height,
    this.alignment = Alignment.center,
  });

  final AlignmentGeometry alignment;

  @override
  Widget build(
    BuildContext context,
    Widget child,
    AnimationController controller,
    EffectEntry entry,
  ) {
    _validateDimensions();
    final animation = buildAnimation(controller, entry);
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (_, child) => FractionallySizedBox(
        widthFactor: width ? math.max(0, animation.value.dx) : null,
        heightFactor: height ? math.max(0, animation.value.dy) : null,
        alignment: alignment,
        child: child,
      ),
    );
  }
}

extension SizeEffectExtensions<T extends AnimateManager<T>> on T {
  /// Animates pixel dimensions; parent constraints take precedence.
  T size({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    Offset begin = Offset.zero,
    required Offset end,
  }) => addEffect(
    SizeEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      begin: begin,
      end: end,
    ),
  );

  /// Animates width in pixels while preserving the child's natural height.
  T width({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double begin = 0,
    required double end,
  }) => addEffect(
    SizeEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      begin: Offset(begin, 0),
      end: Offset(end, 0),
      height: false,
    ),
  );

  /// Animates height in pixels while preserving the child's natural width.
  T height({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double begin = 0,
    required double end,
  }) => addEffect(
    SizeEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      begin: Offset(0, begin),
      end: Offset(0, end),
      width: false,
    ),
  );

  /// Animates factors of both available dimensions (1.0 means 100%).
  T sizePct({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    Offset begin = Offset.zero,
    required Offset end,
    AlignmentGeometry alignment = Alignment.center,
  }) => addEffect(
    FractionalSizeEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      begin: begin,
      end: end,
      alignment: alignment,
    ),
  );

  /// Animates a factor of the bounded available width.
  T widthPct({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double begin = 0,
    required double end,
    AlignmentGeometry alignment = Alignment.center,
  }) => addEffect(
    FractionalSizeEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      begin: Offset(begin, 0),
      end: Offset(end, 0),
      height: false,
      alignment: alignment,
    ),
  );

  /// Animates a factor of the bounded available height.
  T heightPct({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double begin = 0,
    required double end,
    AlignmentGeometry alignment = Alignment.center,
  }) => addEffect(
    FractionalSizeEffect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      begin: Offset(0, begin),
      end: Offset(0, end),
      width: false,
      alignment: alignment,
    ),
  );
}
