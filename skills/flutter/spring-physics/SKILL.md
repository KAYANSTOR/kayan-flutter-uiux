---
name: spring-physics
description: Spring physics. Use for Flutter spring physics implementation, review, and testing.
---

# Spring physics

## Implementation procedure
1. Inspect the host app's architecture, existing components, theme, and dependencies. Preserve business logic and branding.
2. Use SpringDescription and SpringSimulation with bounded values; stop controllers when hidden; use reduced-motion branch.
3. Integrate the smallest applicable implementation. Keep host state and async effects outside presentation widgets.
4. Verify the acceptance test below before reporting success.

## Implementation reference
Read [kayan_motion source](../../../packages/kayan_motion/lib/kayan_motion.dart) before use. The following is a usage/API fragment, not a standalone app; identifiers not defined here belong to the host.

```dart
KayanMotion.spring
```

Do not claim features unsupported by this package; when the fragment references a Flutter SDK or external API, verify its version and implement the missing host integration. Use the [catalog](../../../catalogs/flutter-libraries.json) to select external dependencies only when needed.

## Acceptance and verification
- Measure overshoot, settle time and no runaway ticker.
- Run flutter analyze and the relevant widget tests. Test Arabic RTL and LTR, dark/light, increased text scale, keyboard/focus, and reduced motion as applicable.
- Keep interaction and accessibility intact; no fabricated test results. For GPU/animation changes, record profile-mode device measurements.

## Sources
- [Official Flutter agent references](../../../upstream/flutter-agent-plugins/README.md) (optional archive; read only relevant guidance).
- [Toolkit status and boundaries](../../../docs/TOOLKIT.md).


## Implemented toolkit option
```dart
KayanSpringValue(value: expanded ? 1 : 0, builder: (context, value) => Transform.scale(scale: .96 + .04 * value, child: child))
```
The package provides damped spring simulation and reduced-motion snapping.

