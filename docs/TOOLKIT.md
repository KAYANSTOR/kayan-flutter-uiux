# Kayan Flutter Toolkit — 0.1.0
Five private path packages, with no copied upstream implementation. Flutter 3.29.3 is the initial CI baseline.
- kayan_ui: tokens, themes, buttons, cards, fields, state panels, sheets, adaptive navigation.
- kayan_motion: duration policy, press, reveal, page route.
- kayan_effects: bounded frosted glass (not liquid refraction), gradient, glow, particles.
- kayan_ai_ui: state orb, streaming text, tool cards, draggable assistant.
- kayan_icons: icon aliases, animated icon switch.

Run from apps/showcase: flutter create --platforms=android,web --project-name kayan_showcase . ; flutter pub get ; flutter run.
Use path dependencies from packages or a Git dependency with a pinned commit and package path. The repository is private; consumers need access. No runtime dependency on upstream snapshots.
Status: initial implementation, not production-certified until CI and device profiling pass. No native Android APK or physical-device performance test is included.

