# Flutter Animate Plus example

[Open the live demo](https://animate.hensell.dev/), or run it locally below.

Run the five interactive demos from this directory:

```sh
flutter pub get
flutter run -d chrome
```

Overview introduces the library and links to the demos and scroll-visibility recipe. Visual combines color and
blur effects. Adapters connects a slider and scroll position to animations.
Effects shows 52 demonstrations, including named presets, layout-size effects and a fragment shader. Playground is a small
editable starting point. Search or filter the effect catalog, then open **View code** to copy its chain. **Pause animation** holds the current progress; **Resume animation** continues it. Use **Replay animation** to restart. Reduced-motion preferences show static previews, with an explicit session opt-in.
Navigation adapts to phone, landscape and desktop sizes.
The **About** button is available from every section and links to Hensell's
portfolio, Ko-fi, the package, source and original gskinner project.

## Web deployment

The example is published on Cloudflare Pages at
[animate.hensell.dev](https://animate.hensell.dev/), with an active HTTPS custom
domain verified in the browser. The final recipe layout was checked publicly in
Chrome after deployment. See [build, deployment and domain setup](../doc/web-deployment.md).
Deploying this example does not publish the package on pub.dev.

## Verify

```sh
flutter analyze
flutter test
flutter build web --release
```

## Physical-device rendering probe

```sh
flutter run --no-pub -t tool/device_render_probe.dart -d DEVICE_ID
```

The diagnostic target compares synchronized text scaling with default, low,
medium and high filtering beside a native Transform.scale reference. Pause the comparison to inspect edges, and scroll
down for shimmer, blur, ColorEffect and fragment shader samples. This is a manual rendering
probe for upstream #149; a successful launch does not prove jitter is fixed on
every renderer. Run `flutter run -t lib/main.dart -d DEVICE_ID` to return to the
normal example.

## Regenerate documentation media

Requires Flutter and FFmpeg on your machine. `FLUTTER_ROOT` must point at your
Flutter SDK, which supplies the Roboto and Material Icons fonts.

```sh
flutter test tool/capture_media.dart --dart-define=FLUTTER_ROOT=/absolute/path/to/flutter
for clip in overview effects visual adapters; do
  ffmpeg -y -framerate 20 -i "build/media-frames/$clip/frame-%03d.png" \
    -filter_complex 'split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=3' \
    -loop 0 "../doc/media/$clip.gif"
done
```

The capture harness renders the actual Flutter widgets with deterministic
animation timestamps, including the shader, and writes four static PNGs to
`doc/media` plus one frame sequence per GIF. Each GIF is 600×780 at 20 fps.
Overview captures three 1.2-second cycles; Visual captures its seven-second
forward and reverse directions. Adapters drives the actual slider through a
smooth round trip. Overview and Effects intentionally restart their entrance
animation at the loop boundary. The frame directories are cleared before capture so an
older, longer sequence cannot append stale frames.

| Clip | Frames | Duration | GIF size in bytes |
| --- | --- | --- | --- |
| Overview | 72 | 3.6 seconds | 442,666 |
| Effects | 60 | 3 seconds | 290,233 |
| Visual | 280 | 14 seconds | 3,175,733 |
| Adapters | 60 | 3 seconds | 436,079 |

These sizes describe the 5.1.0 candidate capture and can change after a UI or
encoder update. The PNG alternatives are `overview.png`, `effects.png`,
`visual.png` and `adapters.png`. Review regenerated GIFs in playback, including
the loop boundary, before replacing published media. The capture tool is opt-in
and outside the regular test suite; it does not replace hardware testing on
every platform or renderer.

## Playback recipes and frame scheduling

Run `flutter run -t lib/recipes/playback_recipes.dart` for retained exits with independent delays, spring playback and implicit endpoints. See [the recipe guide](../doc/playback-recipes.md) for contracts and alternatives.

Run `flutter run --profile -t tool/delay_frame_probe.dart -d DEVICE_ID` to compare static content, an initial delay, an effect delay and a repeating effect delay. `DELAY_PROBE` logs count delivered frame timings and controller notifications during a one-second measurement window; these counts are not a visual FPS benchmark.
