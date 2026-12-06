# Spring-driven timelines

`SpringAdapter` uses Flutter's `SpringSimulation` to drive an ordinary `Animate`
timeline. Keep the adapter in your state and change its `target` when input
changes. No ticker provider or separately owned animation controller is needed.

```dart
late final spring = SpringAdapter(target: widget.selected ? 1 : 0);

@override
void didUpdateWidget(MyCard oldWidget) {
  super.didUpdateWidget(oldWidget);
  spring.target = widget.selected ? 1 : 0;
}

@override
Widget build(BuildContext context) => widget.child
  .animate(adapter: spring)
  .scaleXY(begin: 1, end: 1.08, curve: Curves.linear);
```

`Animate` attaches and detaches the adapter with its own lifecycle. The adapter
never disposes the controller. It can attach to one animation at a time; create
one instance per independently animated child.

## Initial state and physics

By default, attachment starts settled at `target`, with no initial spring run.
Supply `initialValue` to animate on mounting:

```dart
final spring = SpringAdapter(
  initialValue: 0,
  target: 1,
  spring: const SpringDescription(mass: 1, stiffness: 180, damping: 20),
);
```

Import `package:flutter/physics.dart` to configure `SpringDescription` or
`Tolerance`. All spring parameters and tolerances must be positive and finite;
targets and initial values must be finite and within 0–1. Zero damping is
rejected because it would prevent the spring from settling. The default spring
uses mass 1, stiffness 180 and damping 20.

The initial transition starts asynchronously so effect listeners can mount.
Later target changes start immediately. Assigning the same target leaves the
current run intact. Changing the target preserves the current visible position
and velocity; the spring then continues toward the new destination. Once it
settles within the configured tolerance, progress becomes exactly the target
and the ticker stops.

Progress is bounded to 0–1 so it remains safe for effects such as Fade.
Underdamped springs can oscillate around interior targets. Excursions beyond
0–1 are clipped, and the exposed velocity is zero on those clipped plateaus.
Retargeting during a plateau therefore starts from the visible boundary with
zero velocity. This API does not provide unrestricted visual overshoot.

## Effect timing and callbacks

The spring determines physical playback time. Effect durations and delays
still define their intervals within the shared timeline; they do not set the
spring's settling time. An effect curve transforms the spring's progress, so a
linear curve gives the most direct physical result.

A decreasing destination uses Flutter's reverse animation status. Effect
`reverseCurve` follows the existing rule: changing direction during an active
excursion retains that excursion's curve until a terminal status is reached.
Spring oscillations themselves do not repeatedly change controller direction.
An idle interior controller can still report a directional status after its
initial value is assigned. Before the next run, the adapter normalizes that
status to dismissed without changing its value, then starts the new direction.

`Animate.onPlay` is not called for adapter-driven playback. `onComplete` follows
Flutter's completed status: it fires when a forward run settles, including at
an interior target such as 0.6. Reverse runs settle with dismissed status.
`ListenEffect` follows actual progress. `CallbackEffect` uses timeline crossing
heuristics designed for directional playback; an oscillating spring can invoke
its callback more than once. Use completion or application state for actions
that must happen once.

## Ownership and reduced motion

While attached, let the adapter exclusively control playback. Do not combine
it with `Animate.value`, `Animate.target` or imperative calls to the same
controller. `Animate.autoPlay` and its initial `delay` do not control adapters.
Use `initialValue` to request an initial transition and `target` for later input.

Detaching cancels pending initial playback and stops an active spring. You can
use an external controller after detaching; detach before disposing that
controller. Reattaching reapplies `initialValue`, or starts settled at the latest
target if it is omitted. A hot-reload restart follows the same attachment rule.
`updateValue(value)` is equivalent to assigning `target`.

When Flutter requests reduced motion, new runs on a normal controller jump to
their target. A controller with `AnimationBehavior.preserve` keeps the physical
simulation. This policy is checked when a run starts; it does not interrupt an
already-running spring when the platform preference changes.
