# Kayan Flutter Toolkit — 0.1.0 development preview
Five private packages, original implementation without copying upstream code. CI and package baseline: Flutter 3.50.1 stable / Dart 3.14.0. Material UI 1.12.0 is the standalone Material implementation; host apps must migrate their Material imports and localization delegates before consuming these APIs. Phase 2 changes require fresh CI and real-device verification.

| Package | Implemented APIs |
|---|---|
| kayan_ui | KayanTokens, kayanTheme, KayanButton, KayanAsyncButton, KayanCard, KayanField, KayanStatePanel, KayanAdaptiveNavigation, showKayanSheet, KayanSkeleton, KayanMetricCard, KayanSwipeConfirm, KayanAdaptiveGrid |
| kayan_motion | KayanMotion, KayanPress, KayanReveal, kayanRoute, KayanSpringValue, KayanMorph, KayanStagger, KayanMagnetic, KayanLottieAsset, KayanRiveAsset |
| kayan_effects | KayanGlass (frosted blur, not true refraction), KayanGlow, KayanGradient, KayanParticles, KayanMesh (runtime fragment shader with fallback), KayanPerspective, KayanAnimatedBorder, KayanLiquidGlassLayer, KayanLiquidGlassSurface, KayanInteractiveTilt |
| kayan_ai_ui | KayanAgentOrb, KayanStreamingText (plain text), KayanToolCard, KayanFloatingAssistant, KayanWaveform (host samples), KayanAgentActivity, KayanStreamingMarkdown, KayanChatComposer, KayanVoiceControls |
| kayan_icons | KayanIcons, KayanAnimatedIcon |

Showcase includes interactive components, effects, assistant states and five UI template examples. The examples are not business applications and do not execute payments or AI tools.
Run from apps/showcase: flutter create --platforms=android,web --project-name kayan_showcase . ; flutter pub get ; flutter run --enable-flutter-gpu (supported native platforms); set the native GPU metadata for release builds as in CI.
Use path dependencies or a Git dependency pinned to an approved commit and package path. The repository is private; consumers need access. No runtime dependency on upstream snapshots.
Status: initial development implementation. CI must pass and real-device profiling, golden baselines, accessibility verification and release builds must be completed before production adoption. GPU refraction is integrated via liquid_glass_renderer 1.0.0-dev.3 (Apache-2.0, prerelease); true glass requires Impeller and Flutter GPU enabled in the host. Web uses the renderer's non-refractive fallback. Rive 0.14.11 and Lottie 3.8.2 (MIT) play host-owned licensed assets. Showcase includes an original Lottie asset; an upstream Rive rating fixture with its MIT notice is now bundled. Actual native and web rendering, accessibility, and physical-device performance remain to be verified. Streaming Markdown uses flutter_markdown_plus 1.0.12; it blocks automatic image requests and delegates HTTPS links. Chat composer and voice controls are host-controlled. Actual microphone capture and backend integration remain separate. No fabricated test or benchmark results.

