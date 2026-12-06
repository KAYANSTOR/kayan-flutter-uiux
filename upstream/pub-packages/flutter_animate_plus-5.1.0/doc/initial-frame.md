# Zero-duration first frames

`preRenderZeroDuration` lets an automatic animation whose **entire resolved
timeline is zero duration** display its final effect values from its first
build. It defaults to `false`, preserving the usual deferred initial playback.

```dart
Text('Already hidden')
  .animate(preRenderZeroDuration: true)
  .fadeOut(duration: Duration.zero);
```

The same option is available on `Animate`, `AnimateList` and their `.animate()`
extensions. For a list with a positive stagger interval, only children whose
initial delay is zero qualify immediately; later children retain their normal
delayed playback.

## When it applies

Pre-rendering applies before initial automatic playback when all these
conditions hold:

- The resolved timeline duration and the animation's initial `delay` are zero.
- Automatic playback is enabled, including an `onInit` bool override.
- The controller is internally owned, idle, and still at value zero.
- No explicit `value`, `target`, external `controller` or `adapter` is supplied.

A zero-duration effect inside a longer timeline retains normal behavior.
Effect delays that extend the timeline also prevent this mode from applying.
Explicit `autoPlay: false` prevents it unless `onInit` returns `true`;
`onInit: (_) => false` prevents it even when `autoPlay` is otherwise enabled.
Setting a nonzero controller value or starting it from `onInit` preserves that
initial controller state.

## Playback and callbacks

This option changes the animation value used to build effects, not the
controller's initial value or status. During the first build a fade-out can
therefore have opacity zero while its controller is still dismissed at zero.
Playback starts asynchronously after effect listeners have mounted.

`onInit` still runs while the internal controller is created. `onPlay`,
`onComplete`, `CallbackEffect` and `ListenEffect` still follow actual controller
playback; pre-rendering itself emits no callback or synthetic listener event.
For automatic zero-duration playback, `onPlay` precedes `onComplete`.
Subsequent manual controller changes and reverse playback use real values.

Separately, a callback at time zero now fires once when a zero-duration
controller starts forward, with either setting of this option. Assigning a
controller value manually retains the usual callback crossing rules.

## Custom effects and restarts

Effects that build their animation through `EffectEntry.buildAnimation`
participate in pre-rendering. Custom effects that read the controller directly
see its real value and are not guaranteed to display their final state on the
first build. Status and listener subscriptions remain attached to the real
animation in either case.

Ordinary rebuilds do not reapply the initial preview after playback has
started. A hot-reload restart reevaluates the initial conditions when
`Animate.restartOnHotReload` is enabled. Disposal cancels pending playback as
usual.
