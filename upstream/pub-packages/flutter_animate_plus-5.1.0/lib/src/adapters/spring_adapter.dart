import 'dart:async';

import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

import 'adapter.dart';

/// Drives an Animate timeline with Flutter's [SpringSimulation].
///
/// Keep one adapter across rebuilds and assign [target] to retarget the spring.
/// Attachment starts settled at [target], unless [initialValue] is supplied;
/// that initial transition starts asynchronously so effect listeners can mount.
/// A changed target preserves the current visible position and velocity.
/// Progress is clamped to 0–1, with zero visible velocity while the spring is
/// outside that range. Interior targets can oscillate within those bounds.
///
/// The spring controls elapsed time independently of effect durations. Effects
/// still use their durations/delays to partition the timeline and their curves
/// to transform progress. Decreasing targets use reverse animation status, so
/// effect reverse curves follow the usual uninterrupted-excursion rules.
/// `Animate.onPlay` is not called; `Animate.onComplete` follows Flutter's
/// completed status, including a forward spring settling at an interior target.
/// CallbackEffect's loop-detection heuristics do not support oscillating
/// progress: timeline callbacks can fire repeatedly. Use completion or app state
/// for actions that must happen once.
///
/// This adapter exclusively controls its attached controller. Do not also drive
/// that controller manually or configure Animate.value/target. Attach to only
/// one animation at a time. Detaching cancels pending playback and stops the
/// adapter's active run; it never disposes the controller. It can be reattached.
/// For normal controllers, a platform reduced-motion request makes subsequent
/// target changes immediate. AnimationBehavior.preserve retains the spring.
class SpringAdapter extends Adapter {
  SpringAdapter({
    double target = 0,
    this.initialValue,
    this.spring = const SpringDescription(mass: 1, stiffness: 180, damping: 20),
    this.tolerance = const Tolerance(),
  }) : _target = target {
    _checkProgress(target, 'target');
    if (initialValue != null) _checkProgress(initialValue!, 'initialValue');
    for (final entry in {
      'spring.mass': spring.mass,
      'spring.stiffness': spring.stiffness,
      'spring.damping': spring.damping,
      'tolerance.distance': tolerance.distance,
      'tolerance.velocity': tolerance.velocity,
      'tolerance.time': tolerance.time,
    }.entries) {
      if (!entry.value.isFinite || entry.value <= 0) {
        throw ArgumentError.value(
          entry.value,
          entry.key,
          'Must be positive and finite',
        );
      }
    }
  }

  /// Initial progress on each attachment. Null starts settled at [target].
  final double? initialValue;

  /// Flutter spring parameters; all must be positive and finite.
  final SpringDescription spring;

  /// Positive, finite tolerances used to determine when the spring settles.
  final Tolerance tolerance;

  double _target;
  AnimationController? _source;
  _SpringProgressSimulation? _run;
  Timer? _pending;
  int _generation = 0;
  bool _attaching = false;

  /// Destination in 0–1. Setting the same target leaves the current run intact.
  /// While detached, changes are remembered for the next attachment.
  double get target => _target;
  set target(double value) {
    _checkProgress(value, 'target');
    if (value == _target) return;
    _target = value;
    if (_source == null) return;
    if (_attaching) {
      _schedule();
    } else {
      _pending?.cancel();
      _pending = null;
      _start();
    }
  }

  static void _checkProgress(double value, String name) {
    if (!value.isFinite || value < 0 || value > 1) {
      throw ArgumentError.value(
        value,
        name,
        'Must be finite and between 0 and 1',
      );
    }
  }

  @override
  void attach(AnimationController controller) {
    if (_source != null) throw StateError('SpringAdapter is already attached.');
    if (controller.lowerBound > 0 || controller.upperBound < 1) {
      throw ArgumentError.value(
        controller,
        'controller',
        'Bounds must contain 0–1',
      );
    }
    // Own lifecycle directly: config creates a separate interpolation ticker
    // and assigns value before returning, which can reenter detach via listeners.
    // updateValue is overridden below so it never uses that base-class state.
    _source = controller;
    final generation = ++_generation;
    _attaching = true;
    try {
      controller.value = initialValue ?? _target;
    } finally {
      _attaching = false;
    }
    if (_source != controller || generation != _generation) return;
    if (controller.value != _target) _schedule();
  }

  void _schedule() {
    _pending?.cancel();
    final generation = _generation;
    _pending = Timer(Duration.zero, () {
      _pending = null;
      if (_source != null && generation == _generation) _start();
    });
  }

  void _start() {
    final controller = _source!;
    final generation = ++_generation;
    final position = controller.value;
    final velocity = controller.velocity;
    final destination = _target;
    if (position == destination && velocity == 0) {
      if (_run != null) {
        _run = null;
        controller.value = destination;
      }
      return;
    }
    final reverse = destination < position;
    // Setting an initial interior value leaves an idle controller with forward
    // status. End that nominal excursion before starting a real one, so reverse
    // curves can select the new direction. No value notification is emitted.
    if (!controller.isAnimating &&
        (controller.status == AnimationStatus.forward ||
            controller.status == AnimationStatus.reverse)) {
      controller.animateBack(position, duration: Duration.zero);
      if (_source != controller || _generation != generation) return;
    }
    if (SemanticsBinding.instance.disableAnimations &&
        controller.animationBehavior == AnimationBehavior.normal) {
      _run = null;
      if (reverse) {
        controller.animateBack(destination, duration: Duration.zero);
      } else {
        controller.animateTo(destination, duration: Duration.zero);
      }
      return;
    }
    late final _SpringProgressSimulation simulation;
    simulation = _SpringProgressSimulation(
      SpringSimulation(
        spring,
        position,
        destination,
        velocity,
        tolerance: tolerance,
      ),
      destination,
      () {
        // Release ownership before terminal callbacks can start another run.
        if (identical(_run, simulation)) _run = null;
      },
    );
    _run = simulation;
    final future = reverse
        ? controller.animateBackWith(simulation)
        : controller.animateWith(simulation);
    future.whenCompleteOrCancel(() {
      if (identical(_run, simulation)) _run = null;
    });
  }

  /// Equivalent to assigning [target]; does not use Adapter's interpolation.
  @override
  void updateValue(double value) => target = value;

  @override
  void detach() {
    _generation++;
    _pending?.cancel();
    _pending = null;
    final controller = _source;
    final running = _run != null;
    _source = null;
    _run = null;
    if (running) controller?.stop();
    super.detach();
  }
}

// Keep values safe for every timeline effect, including opacity. The physical
// simulation remains Flutter's; only its exposed progress and velocity clamp.
class _SpringProgressSimulation extends Simulation {
  _SpringProgressSimulation(this.spring, this.target, this.onDone);

  final SpringSimulation spring;
  final double target;
  final VoidCallback onDone;

  @override
  double x(double time) =>
      spring.isDone(time) ? target : spring.x(time).clamp(0.0, 1.0);

  @override
  double dx(double time) {
    if (spring.isDone(time)) return 0;
    final position = spring.x(time);
    final velocity = spring.dx(time);
    return position < 0 ||
            position > 1 ||
            (position == 0 && velocity < 0) ||
            (position == 1 && velocity > 0)
        ? 0
        : velocity;
  }

  @override
  bool isDone(double time) {
    final done = spring.isDone(time);
    if (done) onDone();
    return done;
  }
}
