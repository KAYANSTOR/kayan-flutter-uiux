# Optional APIs in 5.1

Existing chains keep their defaults. These additions work with both `flutter_animate.dart` and `flutter_animate_plus.dart` imports.

## Reverse curves

```dart
label.animate(onPlay: (controller) => controller.forward())
  .moveX(begin: 0, end: 100,
    curve: Curves.easeIn,
    reverseCurve: Curves.easeOut);
```

Call `controller.reverse()` after reaching the end to use the reverse curve. Effects inherit `reverseCurve` from the preceding effect, just like `curve`. With no reverse curve, behavior remains unchanged. Direction follows Flutter's `CurvedAnimation` contract: reversing midway retains the active curve until an endpoint is reached to avoid jumping. `repeat(reverse: true)` follows the same SDK status behavior; it does not guarantee a curve change at every cycle boundary. Adapter values do not carry source direction. `Animate.target` continues to use `animateTo` (forward status), even for a smaller target; use an explicit controller reverse when you need reverse-curve selection.

## Layout size

```dart
box.animate().width(begin: 40, end: 200);
box.animate().size(begin: const Offset(40, 20), end: const Offset(200, 80));
box.animate().widthPct(begin: 0.25, end: 1);
```

`SizeEffect` and `FractionalSizeEffect` change layout using `SizedBox` and `FractionallySizedBox`. They are different from paint-only scaling. The target is required; omitted start values are zero. `width` and `height` leave the other dimension unconstrained by the effect. Parent constraints still apply: a tight parent can prevent a requested absolute size.

`sizePct`, `widthPct`, and `heightPct` require bounded space in each animated axis. Fractional values above 1 permit intentional overflow. Endpoints must be finite and non-negative; invalid values fail at build time. Curves that undershoot zero are clamped to zero to avoid invalid constraints. Children and hit testing use the resulting layout.

## Defaults within a subtree

```dart
AnimateDefaults(
  duration: 600.ms,
  delay: 100.ms,
  curve: Curves.easeOut,
  child: Column(children: [
    title.animate().fadeIn(),
    subtitle.animate().fadeIn(duration: 200.ms),
  ]),
);
```

Precedence is explicit effect argument, preceding effect, nearest scoped default, then the global default. Nested scopes override only specified fields. The scoped `delay` belongs to the effect timeline; it is not the one-time `Animate.delay` before playback. A scoped update keeps the existing controller and progress. A controller already running a simulation retains that simulation's timing; later playback uses the updated duration. The unmounted `Animate.duration` getter has no context and reports timing using global defaults.

## Transform notifier values

```dart
final percentage = ValueNotifier<double>(50);
label.animate(adapter: ValueNotifierAdapter(
  percentage,
  transformer: (value) => value / 100,
)).fadeIn();
```

The transformer runs on attachment and on every source notification. Its result must be finite and is clamped to 0–1 before direction filtering or animation. Without a transformer, the existing raw-value behavior is retained.

## Use Flutter transitions with effects

```dart
AnimatedSwitcher(
  duration: 300.ms,
  switchInCurve: Curves.easeOut,
  switchOutCurve: Curves.easeIn,
  transitionBuilder: (child, animation) => child
    .animate(adapter: AnimationAdapter(animation))
    .fadeIn().scaleXY(begin: 0.9),
  child: Text('$count', key: ValueKey(count)),
);
```

`AnimatedSwitcher` keeps outgoing children alive and manages interruption and keys. `AnimationAdapter` copies progress without taking ownership of the source animation. It clamps finite progress to 0–1 and detaches on removal. Configure incoming/outgoing curves on the switcher; the adapter does not forward its status to effect `reverseCurve`. For overshoot, apply the curve to an effect. Removal animations need a retaining parent: a widget cannot paint after it has been unmounted.

## Widget-relative scroll anchors

After layout, resolve a target context using `ScrollAdapter.getPosition(context, alignment: 0.5, offset: -100)`. Alignment 0 reveals the leading edge, 0.5 centers it, and 1 reveals its trailing edge. The result is relative to the nearest scrollable's minimum and is clamped to its reachable range, suitable for that scrollable's adapter `begin` or `end`.

A missing, unbuilt lazy item or context outside a viewport returns null. Recalculate when content or viewport dimensions change. This helper does not observe layout changes for you and resolves only the nearest viewport in nested scrollables.

## Animate once on visibility

The example's `recipes/visibility_demo.dart` integrates [`visibility_detector`](https://pub.dev/documentation/visibility_detector/latest/index.html) with a persistent set of item identities. It waits until a card is 20% geometrically visible, then plays once. History lives above the lazy list items, so scrolling away and back does not replay them. Reduced motion displays the content statically. The detector does not account for obscuring widgets or opacity. This is an example dependency; applications using the library do not acquire it.
