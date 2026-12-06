# Kayan Flutter quality gates — phase 4
CI runs widget tests including viewport sizes 320/480/1024, RTL/LTR, light/dark, large text and accessibility checks. The template gallery tests exercise the five examples. These are automated assertions, not a substitute for physical-device accessibility testing.

## Golden images
Four candidate images generated on Flutter 3.50.1 in run 47608910874 were downloaded and visually reviewed for the initial basic design system fixture, including legible Tajawal text, RTL alignment, and light/dark surfaces. The approved exact PNG SHA-256 digests are committed in packages/kayan_ui/tool/golden/approved.sha256. The Golden visual regression workflow renders the same fixtures and fails if any image differs from those digests. The rendered images are also uploaded for diagnosis. The baseline PNGs themselves are retained in the original workflow artifact (subject to retention); the committed digests are the durable comparison baseline.

Local verification:
```sh
cd packages/kayan_ui
flutter test --update-goldens tool/golden/design_system_golden_test.dart
cd tool/golden
sha256sum --strict --check approved.sha256
```
Generating actual images is not baseline approval. Never replace approved digests without reviewing the changed images. This strict byte-level comparison intentionally flags any encoding changes as well as pixel changes; it covers only the initial design fixture, not every widget.

## Real-device performance
Use profile builds, not debug/emulator FPS. On representative midrange Android and high-refresh Android/iOS devices, record device, OS, refresh rate, renderer, Flutter commit, thermal state, workload and p50/p95/p99 build/raster frame times. Test glass, tilt, Rive/Lottie, scrolling, theme changes and reduced motion. Budgets: 16.67 ms at 60 Hz or 8.33 ms at 120 Hz; report missed frame rate and memory observations. Record measured data only. No device performance measurements have been collected by this branch.

## Release
Require all CI jobs, Android/web artifacts, reviewed golden baselines, microphone permission and capture on hardware, GPU fallback and accessibility verification, license audit, and skill bridge discovery before declaring v1.0.0 production-ready.
