import 'package:flutter/widgets.dart';

/// Default effect timing for descendant Animate widgets.
///
/// Explicit effect arguments and values inherited from preceding effects take
/// precedence. Nested scopes override only the fields they specify. [delay] is
/// an effect timeline delay, not the one-time Animate.delay before playback.
class AnimateDefaults extends StatelessWidget {
  const AnimateDefaults({
    super.key,
    this.duration,
    this.delay,
    this.curve,
    this.reverseCurve,
    required this.child,
  });

  final Duration? duration;
  final Duration? delay;
  final Curve? curve;
  final Curve? reverseCurve;
  final Widget child;

  static AnimateDefaultsData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AnimateDefaultsScope>()?.data;

  @override
  Widget build(BuildContext context) {
    assert(duration == null || !duration!.isNegative);
    assert(delay == null || !delay!.isNegative);
    final parent = maybeOf(context);
    return _AnimateDefaultsScope(
      data: AnimateDefaultsData(
        duration: duration ?? parent?.duration,
        delay: delay ?? parent?.delay,
        curve: curve ?? parent?.curve,
        reverseCurve: reverseCurve ?? parent?.reverseCurve,
      ),
      child: child,
    );
  }
}

/// The effective values in a nested AnimateDefaults scope.
@immutable
class AnimateDefaultsData {
  const AnimateDefaultsData({
    this.duration,
    this.delay,
    this.curve,
    this.reverseCurve,
  });
  final Duration? duration;
  final Duration? delay;
  final Curve? curve;
  final Curve? reverseCurve;

  @override
  bool operator ==(Object other) =>
      other is AnimateDefaultsData &&
      duration == other.duration &&
      delay == other.delay &&
      curve == other.curve &&
      reverseCurve == other.reverseCurve;

  @override
  int get hashCode => Object.hash(duration, delay, curve, reverseCurve);
}

class _AnimateDefaultsScope extends InheritedWidget {
  const _AnimateDefaultsScope({required this.data, required super.child});
  final AnimateDefaultsData data;

  @override
  bool updateShouldNotify(_AnimateDefaultsScope oldWidget) =>
      data != oldWidget.data;
}
