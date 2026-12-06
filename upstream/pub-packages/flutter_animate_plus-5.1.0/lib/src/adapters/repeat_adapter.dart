import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'adapter.dart';

/// Repeats an animation with timer-based pauses between runs.
///
/// Unlike an effect delay, [pause] is outside the controller timeline, so the
/// controller does not tick while waiting. Remove the effect's delay when moving
/// that wait here. Use [initialDelay] for the wait before the first run;
/// `Animate.delay` and `Animate.autoPlay` do not control adapters.
///
/// Each direction counts as one run. With [reverse] and `count: 2`, the animation
/// runs forward once, waits, then reverses once. [count] defaults to infinite;
/// zero leaves the animation at zero without starting it. Pauses hold the value
/// reached by the previous run.
///
/// [period] is the duration of each run, or the controller's duration when null.
/// It must be positive. [pause] and [initialDelay] must be nonnegative. Pauses use
/// wall-clock timers and are not scaled by Flutter's time dilation.
///
/// Keep the adapter instance across rebuilds to preserve playback. Replacing it
/// restarts the sequence. While attached, the adapter controls playback; do not
/// also set `Animate.target` / `Animate.value` or drive its controller directly.
/// It never disposes the controller or changes its duration. Detaching cancels
/// pending waits and stops a run that this adapter started.
///
/// `Animate.onComplete` fires normally when a forward run reaches one.
/// `Animate.onPlay` is not called for adapter-driven playback.
///
/// ```dart
/// final repeat = RepeatAdapter(pause: const Duration(seconds: 2));
/// // Within build:
/// // child.animate(adapter: repeat).shimmer(duration: const Duration(seconds: 1));
/// ```
class RepeatAdapter extends Adapter {
  RepeatAdapter({
    required this.pause,
    this.initialDelay = Duration.zero,
    this.period,
    this.reverse = false,
    this.count,
  }) {
    if (pause < Duration.zero) throw ArgumentError.value(pause, 'pause');
    if (initialDelay < Duration.zero) {
      throw ArgumentError.value(initialDelay, 'initialDelay');
    }
    if (period != null && period! <= Duration.zero) {
      throw ArgumentError.value(period, 'period');
    }
    if (count != null && count! < 0) throw ArgumentError.value(count, 'count');
  }

  /// Idle time between runs, holding the previous endpoint.
  final Duration pause;

  /// Idle time before the first run, holding zero.
  final Duration initialDelay;

  /// Duration of each run, defaulting to the controller's duration.
  final Duration? period;

  /// Whether successive runs alternate forward and reverse.
  final bool reverse;

  /// Number of one-direction runs; null repeats indefinitely.
  final int? count;
  AnimationController? _source;
  Timer? _timer;
  int _generation = 0, _completed = 0;
  bool _backwards = false, _playing = false;

  Duration _period(AnimationController controller) {
    final result = period ?? controller.duration;
    if (result == null || result <= Duration.zero) {
      throw ArgumentError.value(
        result,
        'period',
        'A positive period or controller.duration is required',
      );
    }
    return result;
  }

  @override
  void attach(AnimationController controller) {
    if (count != 0) _period(controller);
    config(controller, 0);
    _source = controller;
    _generation++;
    _completed = 0;
    _backwards = _playing = false;
    controller.addStatusListener(_status);
    if (count != 0) _schedule(initialDelay);
  }

  void _schedule(Duration delay) {
    final generation = _generation;
    _timer?.cancel();
    _timer = Timer(delay, () {
      _timer = null;
      final controller = _source;
      if (controller == null || generation != _generation) return;
      final duration = _period(controller);
      // Like AnimationController.animateTo, shorten normal animations when
      // the platform requests reduced motion; preserve opted-in controllers.
      final scale =
          SemanticsBinding.instance.disableAnimations &&
              controller.animationBehavior == AnimationBehavior.normal
          ? 0.05
          : 1.0;
      final simulation = _RepeatRunSimulation(
        backwards: _backwards,
        seconds:
            duration.inMicroseconds / Duration.microsecondsPerSecond * scale,
      );
      _playing = true;
      // Starting through a simulation avoids a manual value=0 notification
      // between runs, which would look like a reverse crossing to callbacks.
      if (_backwards) {
        controller.animateBackWith(simulation);
      } else {
        controller.animateWith(simulation);
      }
    });
  }

  void _status(AnimationStatus status) {
    if (!_playing ||
        _source == null ||
        status !=
            (_backwards
                ? AnimationStatus.dismissed
                : AnimationStatus.completed)) {
      return;
    }
    _playing = false;
    // A preceding status callback may replace the adapter or take control of
    // playback. Do not queue a new run from a stale terminal notification.
    if (_source!.status != status || _source!.isAnimating) return;
    _completed++;
    if (count != null && _completed >= count!) return;
    _backwards = reverse && !_backwards;
    _schedule(pause);
  }

  @override
  void detach() {
    _generation++;
    _timer?.cancel();
    _timer = null;
    final controller = _source;
    _source = null;
    controller?.removeStatusListener(_status);
    if (_playing) controller?.stop();
    _playing = false;
    super.detach();
  }
}

// One finite, linear controller run. Effect curves remain on their animations.
class _RepeatRunSimulation extends Simulation {
  _RepeatRunSimulation({required this.backwards, required this.seconds});

  final bool backwards;
  final double seconds;

  @override
  double x(double time) {
    final progress = (time / seconds).clamp(0.0, 1.0);
    return backwards ? 1 - progress : progress;
  }

  @override
  double dx(double time) => isDone(time) ? 0 : (backwards ? -1 : 1) / seconds;

  @override
  bool isDone(double time) => time >= seconds;
}
