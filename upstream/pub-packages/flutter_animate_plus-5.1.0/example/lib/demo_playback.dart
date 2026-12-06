import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

/// Shared demo controls. Static mode shows the original, visible content.
class DemoPlayback extends InheritedWidget {
  const DemoPlayback({
    super.key,
    required this.playing,
    required this.staticMode,
    required super.child,
  });

  final bool playing;
  final bool staticMode;

  static DemoPlayback? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DemoPlayback>();

  @override
  bool updateShouldNotify(DemoPlayback oldWidget) =>
      playing != oldWidget.playing || staticMode != oldWidget.staticMode;
}

/// Stops the controller itself, so resuming never includes paused wall time.
class DemoAnimation extends StatefulWidget {
  const DemoAnimation({
    super.key,
    required this.child,
    required this.effects,
    this.repeat = true,
    this.reverse = false,
  });

  final Widget child;
  final Animate Function(Animate animation) effects;
  final bool repeat;
  final bool reverse;

  @override
  State<DemoAnimation> createState() => _DemoAnimationState();
}

class _DemoAnimationState extends State<DemoAnimation>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController controller = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_status);
  bool _backwards = false;
  bool _playing = true;
  bool _static = false;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) {
      _resume();
    } else {
      controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final playback = DemoPlayback.of(context);
    _playing = playback?.playing ?? true;
    _static = playback?.staticMode ?? MediaQuery.disableAnimationsOf(context);
    if (!_playing || _static) controller.stop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _resume();
    });
  }

  void _resume() {
    if (!_playing ||
        !_foreground ||
        _static ||
        controller.duration == null ||
        controller.isAnimating) {
      return;
    }
    if (_backwards) {
      controller.reverse();
    } else if (controller.value < 1) {
      controller.forward();
    } else if (widget.repeat) {
      if (widget.reverse) {
        _backwards = true;
        controller.reverse();
      } else {
        controller.forward(from: 0);
      }
    }
  }

  void _status(AnimationStatus status) {
    if (!_playing || _static || !widget.repeat) return;
    if (status == AnimationStatus.completed) {
      if (widget.reverse) {
        _backwards = true;
        controller.reverse();
      } else {
        controller.forward(from: 0);
      }
    } else if (status == AnimationStatus.dismissed && _backwards) {
      _backwards = false;
      controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) => _static
      ? widget.child
      : widget.effects(
          widget.child.animate(controller: controller, autoPlay: false),
        );

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }
}
