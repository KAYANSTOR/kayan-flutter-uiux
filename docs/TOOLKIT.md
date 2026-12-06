# Kayan Flutter Toolkit — 0.1.0 development preview
Five private packages, original implementation without copying upstream code. CI baseline Flutter 3.29.3; minimum package Flutter 3.27 because Color.withValues is used.

| Package | Implemented APIs |
|---|---|
| kayan_ui | KayanTokens, kayanTheme, KayanButton, KayanAsyncButton, KayanCard, KayanField, KayanStatePanel, KayanAdaptiveNavigation, showKayanSheet, KayanSkeleton, KayanMetricCard, KayanSwipeConfirm, KayanAdaptiveGrid |
| kayan_motion | KayanMotion, KayanPress, KayanReveal, kayanRoute, KayanSpringValue, KayanMorph, KayanStagger, KayanMagnetic |
| kayan_effects | KayanGlass (frosted blur, not true refraction), KayanGlow, KayanGradient, KayanParticles, KayanMesh (runtime fragment shader with fallback), KayanPerspective, KayanAnimatedBorder |
| kayan_ai_ui | KayanAgentOrb, KayanStreamingText (plain text), KayanToolCard, KayanFloatingAssistant, KayanWaveform (host samples), KayanAgentActivity |
| kayan_icons | KayanIcons, KayanAnimatedIcon |

Showcase includes interactive components, effects, assistant states and five UI template examples. The examples are not business applications and do not execute payments or AI tools.
Run from apps/showcase: flutter create --platforms=android,web --project-name kayan_showcase . ; flutter pub get ; flutter run.
Use path dependencies or a Git dependency pinned to an approved commit and package path. The repository is private; consumers need access. No runtime dependency on upstream snapshots.
Status: initial development implementation. CI must pass and real-device profiling, golden baselines, accessibility verification and release builds must be completed before production adoption. True liquid refraction, Rive/Lottie asset integration, Markdown rendering, actual microphone and backend integration are not provided by this toolkit. No fabricated test or benchmark results.

