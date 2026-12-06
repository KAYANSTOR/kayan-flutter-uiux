# Kayan Flutter quality gates — phase 4
CI runs widget tests including viewport sizes 320/480/1024, RTL/LTR, light/dark, large text and accessibility checks. The template gallery tests exercise the five examples. These are automated assertions, not a substitute for physical-device accessibility testing.

## Golden images
The Golden candidate images workflow produces four candidate baselines (light/dark and RTL/LTR). Download the artifact and review every image visually before committing accepted PNGs under packages/kayan_ui/tool/golden/baselines. Run the following on the pinned CI SDK:
```sh
cd packages/kayan_ui
flutter test tool/golden/design_system_golden_test.dart
```
Do not use --update-goldens to hide regressions. Candidate capture is not an approved baseline or a regression pass. After acceptance add the comparison command to mandatory CI.

## Real-device performance
Use profile builds, not debug/emulator FPS. On representative midrange Android and high-refresh Android/iOS devices, record device, OS, refresh rate, renderer, Flutter commit, thermal state, workload and p50/p95/p99 build/raster frame times. Test glass, tilt, Rive/Lottie, scrolling, theme changes and reduced motion. Budgets: 16.67 ms at 60 Hz or 8.33 ms at 120 Hz; report missed frame rate and memory observations. Record measured data only. No device performance measurements have been collected by this branch.

## Release
Require all CI jobs, Android/web artifacts, reviewed golden baselines, microphone permission and capture on hardware, GPU fallback and accessibility verification, license audit, and skill bridge discovery before declaring v1.0.0 production-ready.
