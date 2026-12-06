# Playback recipes

Run the examples from `example/`:

```sh
flutter run -t lib/recipes/playback_recipes.dart
```

The reusable widgets live in `example/lib/recipes/playback_recipes.dart` and have interaction/lifecycle tests in `example/test/playback_recipes_test.dart`.

## Different entry and exit delays — #136

```dart
AnimatePresence(
  visible: showDetails,
  enterDelay: const Duration(milliseconds: 500),
  exitDelay: Duration.zero,
  duration: const Duration(milliseconds: 300),
  child: details,
)
```

The public `AnimatePresence` widget retains its last visible child until exit
finishes. Keep the wrapper mounted and change `visible`. Each direction has a
cancellable idle wait; an interruption continues from current progress. The
transition defaults to fade, or a builder can connect its read-only animation to
an `AnimationAdapter` and an effect chain. Input, focus and semantics are excluded
while hiding or fully transparent. Reduced motion immediately applies the
requested state. See [presence transitions](animate-presence.md).

The example's `DelayedPresence` is now a small wrapper around this API, retaining
its earlier `delayIn`/`delayOut` names for the existing recipe callers.

## Spring motion — #148

```dart
// Keep one instance in State.
final spring = SpringAdapter(target: 0);

// When selection changes:
spring.target = selected ? 1 : 0;

// In build:
child.animate(adapter: spring).scaleXY(begin: .8, end: 1.2);
```

`SpringAdapter` uses Flutter's `SpringSimulation` to drive the effect timeline.
It starts settled by default; supply `initialValue` for an initial spring run.
Retargeting preserves the displayed position and effective velocity. Progress
is clipped to 0..1 so standard effects remain in bounds. An interior target can
oscillate within this range. Effect durations partition the timeline; the spring
controls elapsed playback time. See [spring playback](spring-adapter.md) for
configuration, callbacks and controller ownership.

`SpringScale` now demonstrates this public adapter. Its scale endpoints remain
0.8 and 1.2, with static output when the example's MediaQuery requests reduced
motion. For an unclipped physical coordinate, use Flutter's unbounded controller
with a native AnimatedBuilder/Transform; standard Animate effects expect bounded
progress.

## Implicit endpoint changes — #6

The new [ImplicitAnimate API](implicit-animation.md) retargets Fade, Scale, Slide and Move endpoints independently, with stable keys, cancellable delays and reduced motion. Run `flutter run -t lib/recipes/implicit_demo.dart` for the dedicated example.

The earlier `ImplicitScale` recipe remains available: it lets `TweenAnimationBuilder<double>` own retargeting of normalized selection progress. A `ValueAdapter` supplies that progress to a fixed scale effect (1 to 1.2). Selecting again before completion continues from the interpolated position. This is a supported composition with Flutter's implicit animation API; changing an effect's `end` on regular Animate alone does not gain implicit playback semantics.

## Decide during initialization — #127

```dart
child.animate(
  autoPlay: false,
  onInit: (controller) {
    if (shouldPlay) controller.forward();
  },
).fadeIn();
```

`onInit` now accepts a bool return to choose initial automatic playback, while existing void callbacks such as this manual-control recipe remain valid. Only a bool result overrides autoPlay; incidental values and Futures are ignored. The decision belongs to the internally created controller until autoPlay explicitly changes, and ordinary rebuilds do not rerun onInit. Previously ignored bool returns now affect autoplay; initialization-only callbacks should omit incidental bool returns. See [startup control](startup-control.md) for precedence, exclusions and migration.

## Fade out and back in — #54

```dart
child.animate(
  onPlay: (controller) => controller.repeat(reverse: true),
).fadeOut();
```

Use one opacity effect and reverse it. `.fadeOut().then().fadeIn()` composes two opacity layers: the first remains at zero, so a subsequent opacity layer cannot restore visibility. `FadePulse` demonstrates the single-effect approach. Stop the controller when your desired repetition count is reached if you do not want an indefinite loop.

## Exact shimmer layout — #101

```dart
child.animate().shimmer(padding: 0);
```

The default shimmer padding compensates for edge artifacts and can change layout dimensions. Set it explicitly to zero when an exact height/width is required. `ExactShimmer` demonstrates an 86px child with no added layout size. Removing padding may expose edge artifacts on some rendering paths; verify the appearance on your target device.

## Explicit repaint boundaries — #46

```dart
RepaintBoundary(child: expensiveStaticChild)
    .animate()
    .slideX();
```

A boundary around a static expensive child can isolate its painting while the outer transform moves it. A boundary around the entire animation instead separates its repainting from surrounding content. The two placements have different purposes. Boundaries add compositing/cache overhead and are not a universal speed improvement: compare raster/frame timings in profile mode on the target device before and after adding one. Keep the native widget explicit so placement is reviewable; no package-wide automatic boundary flag is needed.

Original reports: [#136](https://github.com/gskinner/flutter_animate/issues/136), [#148](https://github.com/gskinner/flutter_animate/issues/148), [#6](https://github.com/gskinner/flutter_animate/issues/6), [#127](https://github.com/gskinner/flutter_animate/issues/127), [#54](https://github.com/gskinner/flutter_animate/issues/54), [#101](https://github.com/gskinner/flutter_animate/issues/101), [#46](https://github.com/gskinner/flutter_animate/issues/46).

## Truly idle pauses between shimmer sweeps — #105

`RepeatAdapter(pause: const Duration(seconds: 2))` now provides this behavior in the package. Keep the adapter instance across rebuilds and pass it as `Animate.adapter`; its optional `initialDelay`, `period`, `reverse` and `count` control the sequence. Remove any effect delay that you intend to replace with the idle pause. A direction counts as one run, and a pause holds its previous endpoint. Existing Effect.delay intervals still tick on their shared timeline.

The original standalone recipe remains available:

```dart
IdleShimmer(
  duration: const Duration(milliseconds: 600),
  pause: const Duration(seconds: 2),
  child: content,
)
```

`IdleShimmer` lets its external controller complete one sweep, then uses a cancellable Timer to start the next one. During the pause there is no active animation ticker. Disposal cancels both controller and timer. An effect delay inside a repeating timeline still advances that timeline; an initial `Animate.delay` only postpones the initial start. Neither represents a recurring idle pause.

The focused widget test checks zero transient animation callbacks and no scheduled frame during the waiting interval, then confirms playback resumes and disposal prevents another run. These are activity checks, not an FPS benchmark. In a separate one-second Android profile observation, a static baseline recorded 2 frames/0 notifications, initial Animate.delay 0/0, effect delay 117/120 and repeated effect delay 117/120. Those counts demonstrate continued activity during effect delays; they do not imply a particular rendered frame rate or universal performance result.
