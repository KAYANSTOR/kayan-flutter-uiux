import 'dart:async';

import 'package:flutter/widgets.dart';

/// Builds a presence transition with read-only progress from absent (0) to
/// present (1). The animation instance stays the same for the widget's lifetime.
/// Use transitions that listen to [animation], or an AnimationAdapter to drive
/// an Animate effect chain. The builder is not called for each animation tick.
typedef AnimatePresenceBuilder =
    Widget Function(
      BuildContext context,
      Animation<double> animation,
      Widget child,
    );

/// Retains its last visible child until its exit transition finishes.
///
/// Keep this widget mounted and update [visible]. Entering waits [enterDelay],
/// exiting waits [exitDelay], then playback continues from the current progress.
/// A visibility change cancels the previous wait and pauses any current motion
/// before scheduling its new direction. Pending waits use no animation ticker.
///
/// [builder] receives stable, read-only linear progress from 0 to 1. Its default
/// is a fade. Wrap the animation in a CurveTween or use AnimationAdapter with
/// any standard Animate effect chain to customize the transition.
///
/// A child initially hidden is not mounted. During exit, the last visible child
/// remains mounted; updates to [child] while hidden do not replace it. Entering
/// again uses the latest child, with normal Flutter type/key identity rules.
/// This manages one child, not overlapping keyed replacements like a switcher.
///
/// Input, focus and semantics are excluded while exiting or at progress zero.
/// MediaQuery's reduced-motion preference settles to the requested state
/// immediately, cancelling motion and waits. Re-enabling motion does not replay.
class AnimatePresence extends StatefulWidget {
  const AnimatePresence({
    super.key,
    required this.visible,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.reverseDuration,
    this.enterDelay = Duration.zero,
    this.exitDelay = Duration.zero,
    this.builder,
  });

  /// Whether the child should be present. Keep the wrapper mounted on exit.
  final bool visible;
  final Widget child;

  /// Time for a complete 0-to-1 entrance. Defaults to 300ms independently of
  /// AnimateDefaults and Animate.defaultDuration. Interrupted runs use the
  /// proportional remaining time. Timing updates apply on the next visibility
  /// change and do not restart an active run or wait.
  final Duration duration;

  /// Time for a complete 1-to-0 exit; defaults to [duration].
  final Duration? reverseDuration;

  /// Idle wait before each requested entrance, including the first mount.
  final Duration enterDelay;

  /// Idle wait before each requested exit, holding current progress. If the
  /// child is already at zero it is removed immediately without waiting.
  final Duration exitDelay;

  /// Custom transition; defaults to FadeTransition. See [AnimatePresenceBuilder].
  final AnimatePresenceBuilder? builder;

  @override
  State<AnimatePresence> createState() => _AnimatePresenceState();
}

class _AnimatePresenceState extends State<AnimatePresence>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  Timer? _timer;
  Widget? _retainedChild;
  bool _initialized = false, _requestedVisible = false;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener(_status);
    _animation = _PresenceAnimation(_controller);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(AnimatePresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _validate() {
    for (final entry in {
      'duration': widget.duration,
      'reverseDuration': widget.reverseDuration,
      'enterDelay': widget.enterDelay,
      'exitDelay': widget.exitDelay,
    }.entries) {
      if (entry.value?.isNegative ?? false) {
        throw ArgumentError.value(
          entry.value,
          entry.key,
          'Must be nonnegative',
        );
      }
    }
  }

  void _sync() {
    _validate(); // Reject the whole configuration before changing live state.
    final changed = !_initialized || _requestedVisible != widget.visible;
    _initialized = true;
    _requestedVisible = widget.visible;
    if (widget.visible) _retainedChild = widget.child;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _cancel();
      if (!widget.visible) _retainedChild = null;
      _controller.value = widget.visible ? 1 : 0;
    } else if (changed) {
      _cancel();
      if (!widget.visible && _controller.value == 0) {
        _retainedChild = null;
        return;
      }
      if (widget.visible && _controller.value == 1) return;
      // Snapshot timing for this request; later configuration-only rebuilds
      // neither restart the wait nor change the active controller duration.
      _controller.duration = widget.duration;
      _controller.reverseDuration = widget.reverseDuration ?? widget.duration;
      final generation = _generation;
      _timer = Timer(widget.visible ? widget.enterDelay : widget.exitDelay, () {
        _timer = null;
        if (!mounted || generation != _generation) return;
        if (_requestedVisible) {
          _controller.forward();
        } else {
          _controller.reverse();
        }
      });
    }
  }

  void _cancel() {
    _generation++;
    _timer?.cancel();
    _timer = null;
    _controller.stop();
  }

  void _status(AnimationStatus status) {
    if (status == AnimationStatus.dismissed &&
        !_requestedVisible &&
        _retainedChild != null) {
      setState(() => _retainedChild = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = _retainedChild;
    if (child == null) return const SizedBox.shrink();
    final transition =
        widget.builder?.call(context, _animation, child) ??
        FadeTransition(opacity: _animation, child: child);
    return AnimatedBuilder(
      animation: _animation,
      child: transition,
      builder: (context, child) {
        final inactive = !_requestedVisible || _animation.value == 0;
        return IgnorePointer(
          ignoring: inactive,
          child: ExcludeFocus(
            excluding: inactive,
            child: ExcludeSemantics(excluding: inactive, child: child!),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _cancel();
    _controller.removeStatusListener(_status);
    _controller.dispose();
    super.dispose();
  }
}

// AnimationController.view exposes the controller object at runtime. Keep the
// controller private even when callers inspect the supplied Animation's type.
class _PresenceAnimation extends Animation<double> {
  _PresenceAnimation(this._parent);
  final Animation<double> _parent;

  @override
  double get value => _parent.value;
  @override
  AnimationStatus get status => _parent.status;
  @override
  void addListener(VoidCallback listener) => _parent.addListener(listener);
  @override
  void removeListener(VoidCallback listener) =>
      _parent.removeListener(listener);
  @override
  void addStatusListener(AnimationStatusListener listener) =>
      _parent.addStatusListener(listener);
  @override
  void removeStatusListener(AnimationStatusListener listener) =>
      _parent.removeStatusListener(listener);
}
