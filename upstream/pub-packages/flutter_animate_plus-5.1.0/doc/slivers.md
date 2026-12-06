# Sliver fade and move

`SliverFadeEffect` and `SliverMoveEffect` wrap sliver render objects directly.
Use them on a `SliverList`, `SliverGrid` or another sliver inside a
`CustomScrollView`. Both import paths expose the same API.

```dart
CustomScrollView(
  slivers: [
    SliverList.builder(
      itemCount: 20,
      itemBuilder: (context, index) => ListTile(title: Text('Item $index')),
    ).animate()
      .sliverMove(begin: const Offset(0, 32), end: Offset.zero,
        duration: 600.ms, curve: Curves.easeOutCubic)
      .sliverFade(),
  ],
);
```

For staggered sections, use
`[listSliver, gridSliver].animate(interval: 150.ms).sliverMove().sliverFade()`.
The interval offsets each section's initial playback; it does not animate every
lazy item separately or wait for a section to enter the viewport.

## Fade

`sliverFade` accepts `begin`, `end`, `delay`, `duration`, `curve`, `reverseCurve`
and `alwaysIncludeSemantics`. Defaults match the box fade: no endpoints means
0→1; an end alone starts at 1, and a begin alone ends at 1. The declarative form
is `SliverFadeEffect(...)` inside `Animate(effects: [...], child: sliver)`.

Fade uses Flutter's `SliverFadeTransition`, preserving the child's scroll
geometry. `alwaysIncludeSemantics` defaults to false; setting it to true retains
semantic information even at zero opacity. Invisible content still participates
in hit testing, following the native transition's behavior. Use
`SliverIgnorePointer` when your application needs to disable input while hidden.

## Move and composition

`sliverMove` translates painting by a physical `Offset` in logical pixels,
without changing the sliver's scroll or layout extent. Its defaults are
`begin: Offset(0, -16)` and `end: Offset.zero`. An end alone starts at zero;
a begin alone ends at zero. Endpoints must be finite.

Offsets describe physical screen directions: positive dx moves right and
positive dy moves down. They do not flip automatically for RTL, horizontal
scrolling, reverse scroll direction or growth direction. Choose explicit offsets
when movement should follow your reading or scrolling direction.

`transformHitTests` defaults to true, so pointer coordinates follow the visual
translation. With false, hit testing remains at the original position even while
the painting moves. Neither setting expands ancestor hit-test bounds: translated
content outside an ancestor's interactive area can remain untappable.

The viewport's clipping and lazy layout still apply. Moving a sliver does not
create additional scroll space, request offscreen children that were never laid
out, or make an invisible sliver paint outside the viewport's rules. The wrapper
conservatively reports `hasVisualOverflow: true` to keep viewport clipping active
during movement; its scroll, layout and paint extents remain those of the child.
This is a translation of existing content, not an expansion of virtualized
content or an unclipped overlay.

Use sliver wrappers throughout a chain that surrounds a sliver. Ordinary
`fade`, `move`, `scale`, size effects and other box wrappers are not
interchangeable with sliver effects; they can still animate the box widgets
returned by list/grid delegates.

Timing, scoped defaults and `reverseCurve` follow the same inheritance rules as
other effects. `then()` can sequence compatible sliver effects. For reverse
curves, use a controller that reports reverse status, as described in the
[optional API guide](new-apis.md).

This initial sliver API covers opacity and movement. It does not add sliver
scaling, size animation, visibility detection or outgoing-item retention.

## Run the recipe

From `example/`:

```sh
flutter run -t lib/recipes/sliver_demo.dart
```

You can also open **Sliver animations** from Overview. The recipe composes a
lazy list and grid, staggers their entrances, and provides Replay. Replay starts
from the top. With reduced motion enabled, both sections remain visible without
animation and Replay is disabled. The example preserves list/grid lazy layout;
its animation belongs to each section, not to each item as it is built.
