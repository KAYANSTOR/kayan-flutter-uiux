# Presence with independent enter and exit delays

`AnimatePresence` retains a child while it exits and uses separate, cancellable
waits for each direction. Keep the wrapper mounted and change `visible`:

```dart
AnimatePresence(
  visible: showDetails,
  enterDelay: const Duration(milliseconds: 500),
  exitDelay: Duration.zero,
  duration: const Duration(milliseconds: 300),
  child: details,
);
```

This implements the sequence in [upstream #136](https://github.com/gskinner/flutter_animate/issues/136):
wait before appearing, then fade in; begin fading out immediately on hiding.
The default transition is a fade. Both delays default to zero. A full entrance
lasts `duration` (300 ms by default); a full exit uses `reverseDuration` or the
same duration when omitted. These defaults are independent of `AnimateDefaults`
and the static Animate defaults.

## Use an effect chain or native transition

The optional builder receives context, a stable **read-only** `Animation<double>`
and the retained child. Progress is linear, with 0 absent and 1 present; its
status reflects the current controller direction. The builder runs when the
wrapper builds, not on every tick. Return a listening transition or adapter:

```dart
AnimatePresence(
  visible: showDetails,
  enterDelay: const Duration(milliseconds: 500),
  duration: const Duration(milliseconds: 300),
  builder: (context, animation, child) => child
      .animate(adapter: AnimationAdapter(animation))
      .fade()
      .scaleXY(begin: .9, end: 1)
      .moveY(begin: 12, end: 0),
  child: details,
);
```

Presence owns the elapsed time; effect durations and delays describe positions
within the chain driven by that normalized progress. `AnimationAdapter` retains
its existing behavior: it copies progress, not source direction, so an effect's
`reverseCurve` does not observe the presence controller's reverse status. Use a
native transition with the supplied animation when source status matters.

For a curved native fade without a separately owned CurvedAnimation:

```dart
builder: (context, animation, child) => FadeTransition(
  opacity: animation.drive(CurveTween(curve: Curves.easeInOut)),
  child: child,
),
```

The supplied animation cannot be used to command, replace or dispose the internal
controller. Avoid adding manual listeners during build; use Flutter transition
widgets or manage listener attachment/removal in your own stateful builder.

## Interruption and retention

A visibility change cancels the previous wait, stops motion at its current value,
and starts the new direction's delay. The value holds during that delay without
an active animation ticker. Playback then continues from that value, using the
proportional remaining duration. For example, reversing from progress 0.5 with a
400 ms reverseDuration takes 200 ms after the exit delay.

An initially hidden child is not mounted. Entering mounts it at progress zero;
even a zero delay is scheduled asynchronously so transition listeners can mount
before playback. If hiding while already at zero, the child is removed immediately
without an unnecessary exit wait. Otherwise it remains mounted through the exit
wait and transition, and is removed at zero.

The **last visible child** is retained during exit. Replacing the `child` argument
while `visible` is false does not swap the outgoing content. On reentry the newest
child is used: the same type/key retains its state; a different key/type replaces
it using ordinary Flutter rules, while presence progress continues. This manages
one child, not a stack of outgoing keyed replacements. Use AnimatedSwitcher when
that is the desired behavior.

Removing AnimatePresence itself removes its subtree and cancels its controller
and timer. It cannot retain widgets after its own parent has unmounted it.

## Interaction, accessibility and changing configuration

Pointer input, focus and semantics are excluded from the moment exit is requested,
including its delay, and while progress is zero. During entrance they become
available once progress is greater than zero. Exclusion applies outside custom
builders as well as the default fade. Layout space is retained until the exit
finishes; hidden content then becomes a zero-size placeholder subject to parent
constraints. Sliver presence is outside this box-widget API.

When `MediaQuery.disableAnimations` is true, visibility changes settle immediately:
no waits, no active transition, and hidden children are removed. Enabling reduced
motion during playback or a delay also settles it. Turning reduced motion off does
not replay already consumed changes; a subsequent visibility change animates.

Changing timing without changing visible leaves the pending delay and active
transition unchanged. The next visibility change uses the new timing. Child and
builder updates while visible still rebuild normally. All durations and delays
must be nonnegative; invalid configuration is rejected before changing live state.
Zero duration applies the endpoint after its delay and does not leave a ticker
running. The timers use wall-clock time, independently of Flutter time dilation.
