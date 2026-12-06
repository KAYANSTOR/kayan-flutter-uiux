import 'package:flutter/widgets.dart';

import '../../flutter_animate.dart';

/// Drives an [Animate] animation from a [ValueNotifier]. The value from the
/// notifier should be in the range `0-1`.
/// Supply [transformer] to map other input ranges to animation progress.
///
/// See [Adapter] for information on [direction] and [animated].
class ValueNotifierAdapter extends Adapter {
  ValueNotifierAdapter(
    this.notifier, {
    this.transformer,
    bool? animated,
    Direction? direction,
  }) : super(animated: animated, direction: direction);

  final ValueNotifier<double> notifier;

  /// Maps the notifier value on attachment and on every update, before applying
  /// [Adapter.direction] or animation. Finite results are clamped to `0-1`;
  /// non-finite results throw [ArgumentError] without changing progress.
  /// When omitted, notifier values are passed through as before.
  final double Function(double value)? transformer;

  double _getValue() {
    final transform = transformer;
    if (transform == null) return notifier.value;
    final value = transform(notifier.value);
    if (!value.isFinite) {
      throw ArgumentError.value(value, 'transformer result', 'Must be finite');
    }
    return value.clamp(0.0, 1.0);
  }

  @override
  void attach(AnimationController controller) {
    config(
      controller,
      _getValue(),
      notifier: notifier,
      listener: () => updateValue(_getValue()),
    );
  }
}
