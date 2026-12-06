import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../flutter_animate.dart';

/// An empty effect that all other effects extend.
/// It can be added to [Animate], but has no visual effect.
///
/// Defines the required interface and helper methods for
/// all effect classes. Look at the various effects for examples of how
/// to build new reusable effects. One-off effects can be implemented with
/// [CustomEffect].
@immutable
class Effect<T> {
  /// The specified delay for the effect. If null, will inherit the delay from the
  /// previous effect, or use [Duration.zero] if this is the first effect.
  final Duration? delay;

  /// The specified duration for the effect. If null, will inherit the duration from the
  /// previous effect, or use [Animate.defaultDuration] if this is the first effect.
  final Duration? duration;

  /// The specified easing curve for the effect. If null, will inherit the curve from the
  /// previous effect, or use [Animate.defaultCurve] if this is the first effect.
  final Curve? curve;

  /// The reverse easing curve, inherited from the previous effect when null.
  /// With no inherited reverse curve, [curve] is used in both directions.
  /// Like [CurvedAnimation], a mid-flight reversal retains its current curve
  /// until the controller reaches an endpoint, avoiding a discontinuity.
  final Curve? reverseCurve;

  /// The begin value for the effect. If null, effects should use a reasonable
  /// default value when appropriate.
  final T? begin;

  /// The end value for the effect. If null, effects should use a reasonable
  /// default value when appropriate.
  final T? end;

  const Effect({
    this.delay,
    this.duration,
    this.curve,
    this.reverseCurve,
    this.begin,
    this.end,
  });

  /// Builds the widgets that implement the effect on the target [child],
  /// based on the provided [AnimationController] and [EffectEntry].
  Widget build(
    BuildContext context,
    Widget child,
    AnimationController controller,
    EffectEntry entry,
  ) {
    return child;
  }

  /// Returns an animation based on the controller, entry, and begin/end values.
  Animation<T> buildAnimation(
    AnimationController controller,
    EffectEntry entry,
  ) {
    return entry
        .buildAnimation(controller)
        .drive(Tween<T>(begin: begin, end: end));
  }

  /// Returns a ratio corresponding to the beginning of the specified entry.
  double getBeginRatio(AnimationController controller, EffectEntry entry) {
    int ms = controller.duration?.inMicroseconds ?? 0;
    return ms == 0 ? 0 : entry.begin.inMicroseconds / ms;
  }

  /// Returns a ratio corresponding to the end of the specified entry.
  double getEndRatio(AnimationController controller, EffectEntry entry) {
    int ms = controller.duration?.inMicroseconds ?? 0;
    return ms == 0 ? 0 : entry.end.inMicroseconds / ms;
  }

  /// Check if the animation is currently running / active.
  bool isAnimationActive(Animation animation) {
    AnimationStatus status = animation.status;
    return status == AnimationStatus.forward ||
        status == AnimationStatus.reverse;
  }

  /// Returns an optimized [AnimatedBuilder] that doesn't
  /// rebuild if the value hasn't changed.
  AnimatedBuilder getOptimizedBuilder<U>({
    required ValueListenable<U> animation,
    Widget? child,
    required TransitionBuilder builder,
  }) {
    U? value;
    Widget? widget;
    return AnimatedBuilder(
      animation: animation,
      builder: (ctx, _) {
        if (animation.value != value) widget = null;
        value = animation.value;
        return widget = widget ?? builder(ctx, child);
      },
    );
  }

  /// Returns an [AnimatedBuilder] that rebuilds when the
  /// boolean value returned by the `toggle` function changes.
  AnimatedBuilder getToggleBuilder({
    required ValueListenable<double> animation,
    required Widget child,
    required bool Function() toggle,
    required ToggleEffectBuilder builder,
  }) {
    return AnimatedBuilder(
      animation: _ToggleListenable(animation, toggle),
      builder: (ctx, _) => builder(ctx, toggle(), child),
    );
  }
}

// Subscribe only while the AnimatedBuilder is mounted. Filter notifications,
// rather than caching widgets, so inherited dependencies still rebuild normally.
class _ToggleListenable extends ChangeNotifier {
  _ToggleListenable(this.animation, this.toggle);

  final Listenable animation;
  final bool Function() toggle;
  bool? _value;

  @override
  void addListener(VoidCallback listener) {
    if (!hasListeners) {
      _value = toggle();
      animation.addListener(_update);
    }
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) animation.removeListener(_update);
  }

  void _update() {
    final value = toggle();
    if (value == _value) return;
    _value = value;
    notifyListeners();
  }
}

/// Adds [Effect] related extensions to [AnimateManager].
extension EffectExtensions<T extends AnimateManager<T>> on T {
  /// Adds an [Effect] which has no visual effect. Occasionally useful for
  /// setting inheritable `delay`, `duration`, and `curve` values.
  T effect({
    Duration? delay,
    Duration? duration,
    Curve? curve,
    Curve? reverseCurve,
    double? begin,
    double? end,
  }) => addEffect(
    Effect(
      delay: delay,
      duration: duration,
      curve: curve,
      reverseCurve: reverseCurve,
      begin: begin,
      end: end,
    ),
  );
}
