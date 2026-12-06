import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

import '../code_sample.dart';

void main() => runApp(const MaterialApp(home: PlaybackRecipesPage()));

/// The public presence widget supplies retention, timing and reduced motion.
class DelayedPresence extends StatelessWidget {
  const DelayedPresence({
    super.key,
    required this.visible,
    required this.child,
    this.delayIn = const Duration(milliseconds: 500),
    this.delayOut = Duration.zero,
    this.duration = const Duration(milliseconds: 300),
  });

  final bool visible;
  final Widget child;
  final Duration delayIn, delayOut, duration;

  @override
  Widget build(BuildContext context) => AnimatePresence(
    visible: visible,
    enterDelay: delayIn,
    exitDelay: delayOut,
    duration: duration,
    child: child,
  );
}

/// Keep the public spring adapter and change its target to preserve momentum.
class SpringScale extends StatefulWidget {
  const SpringScale({super.key, required this.selected, required this.child});
  final bool selected;
  final Widget child;
  @override
  State<SpringScale> createState() => _SpringScaleState();
}

class _SpringScaleState extends State<SpringScale> {
  late final SpringAdapter spring = SpringAdapter(
    target: widget.selected ? 1 : 0,
  );

  @override
  void didUpdateWidget(SpringScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    spring.target = widget.selected ? 1 : 0;
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return widget.child
        .animate(
          adapter: reduced ? ValueAdapter(widget.selected ? 1 : 0) : spring,
          autoPlay: false,
        )
        .scaleXY(begin: 0.8, end: 1.2);
  }
}

/// TweenAnimationBuilder owns implicit retargeting; the effect keeps fixed ends.
class ImplicitScale extends StatelessWidget {
  const ImplicitScale({super.key, required this.selected, required this.child});
  final bool selected;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: selected ? 1 : 0),
    duration: const Duration(milliseconds: 200),
    curve: Curves.easeOut,
    child: child,
    builder: (context, value, child) => child!
        .animate(adapter: ValueAdapter(value), autoPlay: false)
        .scaleXY(begin: 1, end: 1.2),
  );
}

/// Manual initialization remains valid alongside bool-returning onInit callbacks.
class ConditionalFade extends StatelessWidget {
  const ConditionalFade({
    super.key,
    required this.shouldPlay,
    required this.child,
  });
  final bool shouldPlay;
  final Widget child;
  @override
  Widget build(BuildContext context) => child
      .animate(
        autoPlay: false,
        onInit: (controller) {
          if (shouldPlay) controller.forward();
        },
      )
      .fadeIn(duration: const Duration(milliseconds: 300));
}

/// One opacity effect reversed in place avoids multiplying two opacity layers.
class FadePulse extends StatelessWidget {
  const FadePulse({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => child
      .animate(onPlay: (controller) => controller.repeat(reverse: true))
      .fadeOut(duration: const Duration(milliseconds: 300));
}

class ExactShimmer extends StatelessWidget {
  const ExactShimmer({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => child
      .animate(onPlay: (controller) => controller.repeat())
      .shimmer(padding: 0, duration: const Duration(seconds: 1));
}

class PlaybackRecipesPage extends StatefulWidget {
  const PlaybackRecipesPage({super.key});
  @override
  State<PlaybackRecipesPage> createState() => _PlaybackRecipesPageState();
}

class _PlaybackRecipesPageState extends State<PlaybackRecipesPage> {
  bool selected = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Playback recipes')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        FilledButton(
          onPressed: () => setState(() => selected = !selected),
          child: Text(selected ? 'Hide / deselect' : 'Show / select'),
        ),
        const SizedBox(height: 24),
        const Text('Entry delay 500ms · exit immediately · fade 300ms'),
        SizedBox(
          height: 60,
          child: DelayedPresence(
            visible: selected,
            child: const Center(child: Text('Retained until fade-out ends')),
          ),
        ),
        const CodeSample(
          code:
              'AnimatePresence(\n  visible: showDetails,\n  enterDelay: 500.ms,\n  exitDelay: Duration.zero,\n  duration: 300.ms,\n  child: details,\n);',
        ),
        const SizedBox(height: 24),
        const Text('SpringAdapter · bounded progress'),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: SpringScale(
              selected: selected,
              child: const Text('Spring scale'),
            ),
          ),
        ),
        const CodeSample(
          code:
              '// Keep the adapter in State.\nfinal spring = SpringAdapter(target: 0);\n\n// On selection changes:\nspring.target = selected ? 1 : 0;\n\nchild.animate(adapter: spring)\n  .scaleXY(begin: .8, end: 1.2);',
        ),
        const SizedBox(height: 24),
        const Text('Implicit retargeting'),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ImplicitScale(
              selected: selected,
              child: const Text('Selection scale'),
            ),
          ),
        ),
        const Text('onInit decides once per mount'),
        ConditionalFade(
          shouldPlay: true,
          child: const Text('Playback allowed'),
        ),
        const SizedBox(height: 24),
        const FadePulse(child: Text('Fade out ↔ fade in')),
        const SizedBox(height: 24),
        const ExactShimmer(
          child: SizedBox(
            height: 86,
            child: Center(child: Text('Shimmer · padding 0')),
          ),
        ),
        const SizedBox(height: 24),
        const RepaintBoundary(child: Text('Explicit repaint isolation')),
      ],
    ),
  );
}

/// Runs one shimmer sweep, then stops ticking during the idle interval.
class IdleShimmer extends StatefulWidget {
  const IdleShimmer({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 600),
    this.pause = const Duration(seconds: 2),
  });

  final Widget child;
  final Duration duration;
  final Duration pause;

  @override
  State<IdleShimmer> createState() => _IdleShimmerState();
}

class _IdleShimmerState extends State<IdleShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..addStatusListener(_status);
  Timer? timer;

  @override
  void initState() {
    super.initState();
    controller.forward();
  }

  void _status(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    timer?.cancel();
    timer = Timer(widget.pause, () {
      if (mounted) controller.forward(from: 0);
    });
  }

  @override
  void didUpdateWidget(IdleShimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    controller.duration = widget.duration;
    if (oldWidget.pause != widget.pause && controller.isCompleted) {
      _status(AnimationStatus.completed);
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.removeStatusListener(_status);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child
      .animate(controller: controller, autoPlay: false)
      .shimmer(duration: widget.duration, padding: 0);
}
