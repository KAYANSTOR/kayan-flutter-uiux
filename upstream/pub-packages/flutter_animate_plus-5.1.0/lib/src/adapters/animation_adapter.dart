import 'package:flutter/widgets.dart';

import 'adapter.dart';

/// Drives effects from an existing animation, such as the animation supplied to
/// an [AnimatedSwitcher.transitionBuilder] or a route transition.
///
/// ```dart
/// AnimatedSwitcher(
///   duration: const Duration(milliseconds: 300),
///   transitionBuilder: (child, animation) => child
///       .animate(adapter: AnimationAdapter(animation))
///       .fadeIn()
///       .scaleXY(begin: 0.9),
///   child: Text('$count', key: ValueKey(count)),
/// )
/// ```
///
/// The source retains ownership of playback and its status. This adapter only
/// copies progress, clamped to 0–1; configure incoming/outgoing curves on the
/// switcher. Effect `reverseCurve` does not observe the source's direction.
/// Apply overshooting curves to effects instead of the source to retain their
/// overshoot. The source is never stopped or disposed by this adapter.
class AnimationAdapter extends Adapter {
  AnimationAdapter(this.animation, {super.direction});

  final Animation<double> animation;
  bool _attached = false;

  double get _progress {
    final value = animation.value;
    if (!value.isFinite) {
      throw ArgumentError.value(value, 'animation.value', 'Must be finite');
    }
    return value.clamp(0.0, 1.0);
  }

  @override
  void attach(AnimationController controller) {
    config(controller, _progress);
    _attached = true;
    animation.addListener(_update);
  }

  void _update() => updateValue(_progress);

  @override
  void detach() {
    if (_attached) animation.removeListener(_update);
    _attached = false;
    super.detach();
  }
}
