import 'dart:async';

import 'package:flutter/widgets.dart';
import '../flutter_animate.dart';

/// Provides a common interface for [Animate] and [AnimateList] to attach [Effect] extensions.
mixin AnimateManager<T> {
  T addEffect(Effect effect) => throw (UnimplementedError());
  T addEffects(List<Effect> effects) {
    for (Effect o in effects) {
      addEffect(o);
    }
    return this as T;
  }
}

/// Because [Effect] classes are immutable and may be reused between multiple
/// [Animate] (or [AnimateList]) instances, an [EffectEntry] is created to store
/// values that may be different between instances. For example, due to an
/// `interval` on `AnimateList`, or from inheriting timing parameters.
@immutable
class EffectEntry {
  const EffectEntry({
    required this.effect,
    required this.delay,
    required this.duration,
    required this.curve,
    this.reverseCurve,
    required this.owner,
  });

  /// The delay for this entry.
  final Duration delay;

  /// The duration for this entry.
  final Duration duration;

  /// The curve used by this entry.
  final Curve curve;

  /// The reverse curve, or null to use [curve] in both directions.
  final Curve? reverseCurve;

  /// The effect associated with this entry.
  final Effect effect;

  /// The [Animate] instance that created this entry. This can be used by effects
  /// to read information about the animation. Effects _should not_ modify
  /// the animation (ex. by calling [Animate.addEffect]).
  final Animate owner;

  /// The begin time for this entry.
  Duration get begin => delay;

  /// The end time for this entry.
  Duration get end => delay + duration;

  /// Builds a sub-animation based on the properties of this entry.
  Animation<double> buildAnimation(
    AnimationController controller, {
    Curve? curve,
    Curve? reverseCurve,
  }) {
    int ttlT = controller.duration?.inMicroseconds ?? 0;
    int beginT = begin.inMicroseconds, endT = end.inMicroseconds;
    Curve interval(Curve curve) =>
        ttlT == 0 ? curve : Interval(beginT / ttlT, endT / ttlT, curve: curve);
    final forward = interval(curve ?? this.curve);
    final reverse = reverseCurve ?? this.reverseCurve;
    if (reverse == null) {
      // The default path still needs no status subscription.
      return controller.drive(CurveTween(curve: forward));
    }
    return _DirectionalAnimation(controller, forward, interval(reverse));
  }
}

// Direction is a controller property, shared across the effect wrappers that
// builds replace. Expando does not keep an otherwise unused controller alive.
final _curveDirections = Expando<_CurveDirection>();

class _CurveDirection {
  _CurveDirection(this.parent);
  final AnimationController parent;
  AnimationStatus? direction;
  int users = 0;
  double? detachedValue;

  void update(AnimationStatus status) {
    direction =
        status == AnimationStatus.forward || status == AnimationStatus.reverse
        ? direction ?? status
        : null;
  }

  void synchronize() {
    // An unobserved controller may have started a new excursion. A rebuild
    // at unchanged progress preserves the direction of the active excursion.
    if (users == 0 && detachedValue != parent.value) direction = null;
    update(parent.status);
  }

  void attach() {
    synchronize();
    if (users++ == 0) parent.addStatusListener(update);
  }

  void detach() {
    if (--users == 0) {
      detachedValue = parent.value;
      parent.removeStatusListener(update);
      // Synchronous rebuilds can replace every subscriber temporarily. Once
      // that turn ends, discard history belonging to an unmounted animation.
      scheduleMicrotask(() {
        if (users == 0) {
          direction = null;
          detachedValue = null;
        }
      });
    }
  }
}

class _DirectionalAnimation extends Animation<double>
    with
        AnimationLazyListenerMixin,
        AnimationLocalListenersMixin,
        AnimationLocalStatusListenersMixin {
  _DirectionalAnimation(this.parent, this.curve, this.reverseCurve)
    : direction = _curveDirections[parent] ??= _CurveDirection(parent);

  final AnimationController parent;
  final Curve curve;
  final Curve reverseCurve;
  final _CurveDirection direction;

  @override
  void didStartListening() {
    direction.attach();
    parent.addListener(notifyListeners);
    parent.addStatusListener(notifyStatusListeners);
  }

  @override
  void didStopListening() {
    parent.removeListener(notifyListeners);
    parent.removeStatusListener(notifyStatusListeners);
    direction.detach();
  }

  @override
  AnimationStatus get status => parent.status;

  @override
  double get value {
    direction.synchronize();
    final active = (direction.direction ?? status) == AnimationStatus.reverse
        ? reverseCurve
        : curve;
    return active.transform(parent.value);
  }
}
