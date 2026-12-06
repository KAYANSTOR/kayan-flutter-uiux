---
name: magnetic-buttons
description: Magnetic buttons. Use for Flutter magnetic buttons implementation, review, and testing.
---

# Magnetic buttons

## Implementation procedure
1. Inspect the host app's architecture, existing components, theme, and dependencies. Preserve business logic and branding.
2. Apply small pointer-only translation without moving hit target; reset on exit; disable for touch/reduced motion.
3. Integrate the smallest applicable implementation. Keep host state and async effects outside presentation widgets.
4. Verify the acceptance test below before reporting success.

## Implementation reference
Read [kayan_motion source](../../../packages/kayan_motion/lib/kayan_motion.dart) before use. The following is a usage/API fragment, not a standalone app; identifiers not defined here belong to the host.

```dart
MouseRegion(onExit: (_) => reset(), child: child)
```

Do not claim features unsupported by this package; when the fragment references a Flutter SDK or external API, verify its version and implement the missing host integration. Use the [catalog](../../../catalogs/flutter-libraries.json) to select external dependencies only when needed.

## Acceptance and verification
- Ensure keyboard and touch activation remain unchanged.
- Run flutter analyze and the relevant widget tests. Test Arabic RTL and LTR, dark/light, increased text scale, keyboard/focus, and reduced motion as applicable.
- Keep interaction and accessibility intact; no fabricated test results. For GPU/animation changes, record profile-mode device measurements.

## Sources
- [Official Flutter agent references](../../../upstream/flutter-agent-plugins/README.md) (optional archive; read only relevant guidance).
- [Toolkit status and boundaries](../../../docs/TOOLKIT.md).


## Implemented toolkit option
```dart
KayanMagnetic(child: child)
```
Pointer offset is bounded; hit tests remain stable and reduced motion is supported.

