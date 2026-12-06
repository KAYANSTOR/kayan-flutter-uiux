# Decide automatic playback in onInit

`onInit` may return a `bool` to override automatic playback for the internally
created controller. Existing callbacks that return nothing continue to work.

```dart
card.animate(
  onInit: (controller) {
    return shouldAnimate;
  },
).fadeIn().scaleXY(begin: .8, end: 1);
```

`false` prevents automatic `forward` and `onPlay`; `true` allows them even when
`autoPlay` is false. Returning nothing, null or another value uses `autoPlay`.
This callback is synchronous: a Future is not awaited or interpreted as a bool.

The decision belongs to the controller. Rebuilds, timing changes and hot-reload
restarts preserve it. Explicitly changing the widget's `autoPlay` value replaces
the stored decision and starts/stops playback as usual. A newly created internal
controller calls `onInit` again. An external controller does not call `onInit`.
Targets, adapters and manual controller operations remain independent of this
initial automatic-playback decision. Starting a controller yourself and then
returning false does not cancel that manual start.

Initial playback observes `Animate.delay`. A later explicit `autoPlay` change
from false to true starts immediately, as before. `AnimateList` forwards the same
callback to each internal controller and preserves its stagger delays.

`AnimateInitCallback` accepts existing typed void callbacks and explicit bool
returns. Its return type is dynamic solely to preserve both Dart call styles;
only a bool affects playback. `AnimateCallback` for `onPlay` and `onComplete`
remains unchanged.

## Migrating callbacks that returned a bool

Bool results that were previously ignored now decide initial autoplay. If an
initialization-only callback happens to return a bool, remove that return to
preserve its earlier playback behavior:

```dart
// Previously the return value was ignored; now it controls autoplay.
card.animate(onInit: (controller) => initializeController(controller));

// Keep the initialization side effect and defer autoplay to the widget setting.
card.animate(onInit: (controller) {
  initializeController(controller);
});
```

This matters when `initializeController` returns bool. Ordinary typed void
callbacks remain accepted; accepting their type does not promise unchanged
behavior for a callback whose invocation produces a bool result.
