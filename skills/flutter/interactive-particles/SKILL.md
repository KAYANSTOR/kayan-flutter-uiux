---
name: interactive-particles
description: Interactive particles. Use for Flutter interactive particles implementation, review, and testing.
---

# Interactive particles

## Implementation procedure
1. Inspect the host app's architecture, existing components, theme, and dependencies. Preserve business logic and branding.
2. Bound count and surface size; keep pointer input separate from painting; render decorative particles without semantics.
3. Integrate the smallest applicable implementation. Keep host state and async effects outside presentation widgets.
4. Verify the acceptance test below before reporting success.

## Implementation reference
Read [kayan_effects source](../../../packages/kayan_effects/lib/kayan_effects.dart) before use. The following is a usage/API fragment, not a standalone app; identifiers not defined here belong to the host.

```dart
KayanParticles(progress: progress, color: color, count: 24)
```

Do not claim features unsupported by this package; when the fragment references a Flutter SDK or external API, verify its version and implement the missing host integration. Use the [catalog](../../../catalogs/flutter-libraries.json) to select external dependencies only when needed.

## Acceptance and verification
- Profile raster time at count 24/80.
- Run flutter analyze and the relevant widget tests. Test Arabic RTL and LTR, dark/light, increased text scale, keyboard/focus, and reduced motion as applicable.
- Keep interaction and accessibility intact; no fabricated test results. For GPU/animation changes, record profile-mode device measurements.

## Sources
- [Official Flutter agent references](../../../upstream/flutter-agent-plugins/README.md) (optional archive; read only relevant guidance).
- [Toolkit status and boundaries](../../../docs/TOOLKIT.md).

