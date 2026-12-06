# Implicit endpoint animation

`ImplicitAnimate` and `Widget.animateImplicitly()` animate changes to `end`.
Fade, Scale, Slide and Move each have an independent clock: changing opacity
while a scale is running preserves the scale's progress. Interrupting either
transition starts its new destination from the value currently displayed.

```dart
card.animateImplicitly(key: ValueKey(item.id))
  .fade(begin: 1, end: dimmed ? .35 : 1, duration: 200.ms)
  .scaleXY(begin: 1, end: selected ? 1.2 : 1, duration: 300.ms)
  .move(begin: Offset.zero, end: Offset(0, lifted ? -12 : 0));
```

The declarative form is equivalent:

```dart
ImplicitAnimate(
  effects: [
    FadeEffect(begin: 1, end: visible ? 1 : 0),
    ScaleEffect(begin: Offset(1, 1), end: Offset(zoom, zoom)),
  ],
  child: card,
);
```

Run the [interactive recipe](../example/lib/recipes/implicit_demo.dart):

```sh
cd example
flutter run -t lib/recipes/implicit_demo.dart
```

## Supported effects

Only the **exact** `FadeEffect`, `ScaleEffect`, `SlideEffect` and `MoveEffect`
classes are accepted. Their existing shorthand methods (`fadeIn`, `fadeOut`,
`scaleXY`, `slideX`, `moveY`, and so on) construct these base classes and work.
Custom subclasses, declarative alias subclasses, presets, slivers, `then`,
callbacks, shaders and all other effects throw `ArgumentError`. This API is a
bounded alternative; regular `Animate` retains its full timeline API.

Scale preserves alignment, filterQuality and transformHitTests; Move preserves
transformHitTests. Changing these visual settings takes effect immediately,
without restarting progress. Slide offsets remain fractions of the child size;
Move offsets remain physical pixels, with the original effects' hit testing,
layout and semantics behavior. Keep parent-data widgets such as Expanded or
Positioned outside ImplicitAnimate.

## Mounting, timing and interruption

- `begin` is used on mounting, with each effect's usual endpoint defaults.
  Equal begin/end values remain idle. Later changes to begin are ignored.
- A changed end samples the old transition with its old curve, then starts a new
  transition. An unchanged end never restarts a clock.
- Timing resolves per field: explicit effect argument, preceding effect's
  resolved value, nearest `AnimateDefaults`, then global Animate defaults
  (zero for delay). A duration/curve/delay change without a new end applies to
  the **next** transition, leaving the active timing unchanged.
- Each resolved delay waits on every new destination. The current value holds
  during this wait without a running ticker. Another destination cancels the
  wait and starts its new delay. Zero duration applies end after any delay.
- `reverseCurve` is rejected in effects or inherited defaults. Every retarget,
  including a decreasing value, advances forward through `curve`.
- Endpoints must be finite; fade endpoints must lie between 0 and 1. Delay and
  duration must be nonnegative. The whole next chain is validated before any
  live slot changes.

Each active effect owns a controller, so this API has a different cost from
Animate's single shared controller. Completed effects stop ticking; pending
delays and controllers are disposed with their state. No public controller,
adapter, target, repeat, reverse or timeline callbacks are exposed here.

## Identity and reduced motion

Effects match by position and exact runtime type. Changing the number or types
resets the whole chain and reapplies begin. Reordering equal types cannot be
distinguished from updating their destinations. Change the widget key to reset
intentionally; use stable item keys to retain progress when a keyed list moves.
Effect instances themselves remain immutable and can be shared.

When `MediaQuery.disableAnimations` is true, new destinations apply immediately,
and active motion or delays stop. Turning that preference off does not replay
updates already consumed. The next changed destination animates normally.
