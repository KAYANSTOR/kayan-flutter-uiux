# Named animation presets

Presets work both in `Animate(effects: [...])` and in effect chains. Existing extension methods keep their behavior and existing return types.

```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_animate_plus/flutter_animate.dart';

final entrance = Animate(
  effects: const [
    FadeInUpEffect(duration: Duration(milliseconds: 600), distance: .25),
  ],
  child: const Text('Hello'),
);

final chained = const Text('Hello').animate()
  .fadeInUp(duration: 600.ms, distance: .25);
```

## Entrance and exit catalog

All constructors below and their corresponding extension methods accept optional `Duration? delay`, `Duration? duration`, `Curve? curve`, and `Curve? reverseCurve`. Omitted timing inherits normally from preceding effects or `AnimateDefaults`. The table lists additional parameters with defaults.

| Declarative class | Chain method | Additional parameters |
| --- | --- | --- |
| `SlideInUpEffect(...)` | `.slideInUp(...)` | `double distance = 1` |
| `SlideInDownEffect(...)` | `.slideInDown(...)` | `double distance = 1` |
| `SlideInLeftEffect(...)` | `.slideInLeft(...)` | `double distance = 1` |
| `SlideInRightEffect(...)` | `.slideInRight(...)` | `double distance = 1` |
| `SlideOutUpEffect(...)` | `.slideOutUp(...)` | `double distance = 1` |
| `SlideOutDownEffect(...)` | `.slideOutDown(...)` | `double distance = 1` |
| `SlideOutLeftEffect(...)` | `.slideOutLeft(...)` | `double distance = 1` |
| `SlideOutRightEffect(...)` | `.slideOutRight(...)` | `double distance = 1` |
| `FadeInUpEffect(...)` | `.fadeInUp(...)` | `double distance = .25` |
| `FadeInDownEffect(...)` | `.fadeInDown(...)` | `double distance = .25` |
| `FadeInLeftEffect(...)` | `.fadeInLeft(...)` | `double distance = .25` |
| `FadeInRightEffect(...)` | `.fadeInRight(...)` | `double distance = .25` |
| `FadeOutUpEffect(...)` | `.fadeOutUp(...)` | `double distance = .25` |
| `FadeOutDownEffect(...)` | `.fadeOutDown(...)` | `double distance = .25` |
| `FadeOutLeftEffect(...)` | `.fadeOutLeft(...)` | `double distance = .25` |
| `FadeOutRightEffect(...)` | `.fadeOutRight(...)` | `double distance = .25` |
| `FlipInXEffect(...)` | `.flipInX(...)` | `Alignment alignment = Alignment.center, double perspective = 1` |
| `FlipInYEffect(...)` | `.flipInY(...)` | `Alignment alignment = Alignment.center, double perspective = 1` |
| `FlipOutXEffect(...)` | `.flipOutX(...)` | `Alignment alignment = Alignment.center, double perspective = 1` |
| `FlipOutYEffect(...)` | `.flipOutY(...)` | `Alignment alignment = Alignment.center, double perspective = 1` |
| `ZoomInEffect(...)` | `.zoomIn(...)` | `double scale = .3, Alignment alignment = Alignment.center` |
| `ZoomOutEffect(...)` | `.zoomOut(...)` | `double scale = .3, Alignment alignment = Alignment.center` |
| `BounceInEffect(...)` | `.bounceIn(...)` | `double scale = .3, Alignment alignment = Alignment.center` |
| `BounceOutEffect(...)` | `.bounceOut(...)` | `double scale = .3, Alignment alignment = Alignment.center` |

Distance is a fraction of the child's size. `SlideInUp` enters from below (+Y), `SlideInDown` from above (−Y), `SlideInLeft` from the left (−X), and `SlideInRight` from the right (+X). Exits move toward their named direction. All slide presets begin or end at zero offset.

`FlipInX`/`FlipOutX` rotate around the X axis; Y variants rotate around Y. Flips cover a quarter turn and include fading. Zoom presets scale between `.3` and `1` while fading. Bounce presets use the same scale/fade composition with `Curves.bounceOut` for entrances and `Curves.bounceIn` for exits unless `curve` is supplied. These are library presets rather than frame-for-frame reproductions of another animation library.

## Declarative aliases for existing variations

These classes inherit the existing base implementation. They accept the same scalar endpoints and configuration as the matching extension, including its default, begin-only, and end-only behavior. Timing arguments are optional as above. No duplicate rendering implementations are introduced.

| Classes | Existing chain methods | Additional parameters |
| --- | --- | --- |
| `FadeInEffect`, `FadeOutEffect` | `.fadeIn()`, `.fadeOut()` | `double? begin` |
| `BlurXEffect`, `BlurYEffect`, `BlurXYEffect` | `.blurX()`, `.blurY()`, `.blurXY()` | `double? begin, double? end` |
| `ScaleXEffect`, `ScaleYEffect`, `ScaleXYEffect` | `.scaleX()`, `.scaleY()`, `.scaleXY()` | `double? begin, double? end, Alignment? alignment, bool? transformHitTests, FilterQuality? filterQuality` |
| `MoveXEffect`, `MoveYEffect` | `.moveX()`, `.moveY()` | `double? begin, double? end, bool? transformHitTests` |
| `SlideXEffect`, `SlideYEffect` | `.slideX()`, `.slideY()` | `double? begin, double? end` |
| `FlipHEffect`, `FlipVEffect` | `.flipH()`, `.flipV()` | `double? begin, double? end, alignment, perspective` (forwarded to `FlipEffect`) |
| `ShakeXEffect`, `ShakeYEffect` | `.shakeX()`, `.shakeY()` | `double? amount, double? hz` |
| `DesaturateEffect` | `.desaturate()` | `double? begin, double? end` |
| `UntintEffect` | `.untint()` | `double? begin, double? end, Color? color` |
| `ShowEffect`, `HideEffect` | `.show()`, `.hide()` | `bool? maintain` |
| `WidthEffect`, `HeightEffect` | `.width()`, `.height()` | `double begin = 0, required double end` |
| `SizePctEffect` | `.sizePct()` | `Offset begin = Offset.zero, required Offset end, AlignmentGeometry alignment = Alignment.center` |
| `WidthPctEffect`, `HeightPctEffect` | `.widthPct()`, `.heightPct()` | `double begin = 0, required double end, AlignmentGeometry alignment = Alignment.center` |

Axis aliases and directional slide constructors calculate an `Offset` from their scalar inputs at construction time and are non-const. Simple forwarding aliases and composed preset constructors support `const`.

## One timeline for a composed preset

A directional fade delegates to a fade effect and a slide effect. Both render using the preset's single resolved timeline entry. Duration, delay, curve and reverse curve apply to the group; composing two effects does not double its duration. Reverse playback uses the existing effect animation behavior, including curve continuity when direction changes mid-flight.

```dart
const Text('Hello').animate()
  .fadeInUp(delay: 100.ms, duration: 600.ms)
  .then()
  .fadeOut(duration: 200.ms);
```

The entrance ends at 700 ms and the exit at 900 ms. No inner timing is introduced. For independent timings or different curves on individual effects, use an ordinary chain such as `.fadeIn(...).slideY(...)` instead of a named composition.
