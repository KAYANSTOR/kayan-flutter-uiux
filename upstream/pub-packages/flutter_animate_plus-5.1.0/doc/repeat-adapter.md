# Repeating with idle pauses

`RepeatAdapter` puts a timer-based pause between animation runs. During that pause,
the controller holds its endpoint and has no active ticker. This is useful for a
periodic shimmer that should rest between passes.

Keep the adapter in your widget's State so ordinary rebuilds preserve playback:

```dart
class PeriodicShimmer extends StatefulWidget {
  const PeriodicShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<PeriodicShimmer> createState() => _PeriodicShimmerState();
}

class _PeriodicShimmerState extends State<PeriodicShimmer> {
  final repeat = RepeatAdapter(
    initialDelay: const Duration(seconds: 2),
    pause: const Duration(seconds: 2),
  );

  @override
  Widget build(BuildContext context) => widget.child
      .animate(adapter: repeat)
      .shimmer(duration: const Duration(seconds: 1));
}
```

`Animate` attaches and detaches the adapter. You do not need a separate dispose
method for this adapter. Removing the animation or replacing its adapter cancels
pending timers and stops the run it was driving; an external controller is never
disposed by the adapter.

## Timing and repetition

| Option | Meaning |
|---|---|
| `pause` | Required, nonnegative wait between runs. Holds the preceding endpoint. |
| `initialDelay` | Nonnegative wait before the first run, holding zero. Defaults to zero. |
| `period` | Positive duration of each run. Defaults to the controller's current duration, including all effect intervals. |
| `reverse` | Alternate forward and reverse runs. Defaults to false. |
| `count` | Number of one-direction runs. Null repeats indefinitely; zero never starts. |

For example, `reverse: true, count: 2` runs 0→1, pauses at 1, then runs 1→0 and
stops. Without reverse, each new run starts at 0 after the pause. A finite sequence
has no trailing timer after its last run. A zero pause repeats without an idle
interval. A positive period or controller duration is required whenever count is
not zero.

The adapter drives a linear timeline and preserves the controller's actual
forward/reverse status. Effect curves, including `reverseCurve`, apply normally.
Runs respect the controller's `AnimationBehavior`: normal animations shorten
when the platform requests reduced motion, while preserve animations retain
their configured duration. Timer pauses use wall-clock time and are not scaled
by Flutter's time dilation. The controller retains normal `TickerMode` behavior;
pauses are not frozen by `TickerMode` or application visibility.

## Ownership and callbacks

While attached, the adapter controls playback. Do not combine it with
`Animate.target`, `Animate.value`, or manual controller playback. Like other
adapters, it ignores `Animate.delay` and does not use `autoPlay`; configure the
first wait with `initialDelay`. Keep one adapter instance per attached animation.
Replacing the adapter restarts its sequence from zero.

`Animate.onComplete` fires when a forward run reaches one. Reverse completion at
zero does not fire that callback. `Animate.onPlay` is not invoked for adapter-driven
playback. Time-zero effects are mounted before the first run, and restarting a
forward run does not emit a synthetic reverse crossing through the timeline.

## Effect delays remain part of the timeline

This adapter does not change the meaning or cost of `Effect.delay`. A delay inside
`.shimmer(delay: ...)`, or another effect, is still part of the active controller
run and may schedule frames. To make a wait between repetitions idle, put that
wait in `RepeatAdapter.pause` and remove the corresponding effect delay. Use
`initialDelay` too if the first pass should wait.

The regression tests verify that the controller is stopped and has no scheduled
ticker frame during the pause. They do not claim that unrelated widgets stop
rendering or that every effect delay in an application is automatically optimized.
