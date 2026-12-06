---
name: gpu-shaders
description: GPU shaders. Use for Flutter gpu shaders implementation, review, and testing.
---

# GPU shaders

## Implementation procedure
1. Inspect the host app's architecture, existing components, theme, and dependencies. Preserve business logic and branding.
2. Declare fragment assets in pubspec; load FragmentProgram once; validate uniforms and handle unsupported rendering.
3. Integrate the smallest applicable implementation. Keep host state and async effects outside presentation widgets.
4. Verify the acceptance test below before reporting success.

## Implementation reference
Read [kayan_effects source](../../../packages/kayan_effects/lib/kayan_effects.dart) before use. The following is a usage/API fragment, not a standalone app; identifiers not defined here belong to the host.

```dart
KayanGlass(enabled: false, child: child)
```

Do not claim features unsupported by this package; when the fragment references a Flutter SDK or external API, verify its version and implement the missing host integration. Use the [catalog](../../../catalogs/flutter-libraries.json) to select external dependencies only when needed.

## Acceptance and verification
- Test shader compile and opaque fallback.
- Run flutter analyze and the relevant widget tests. Test Arabic RTL and LTR, dark/light, increased text scale, keyboard/focus, and reduced motion as applicable.
- Keep interaction and accessibility intact; no fabricated test results. For GPU/animation changes, record profile-mode device measurements.

## Sources
- [Official Flutter agent references](../../../upstream/flutter-agent-plugins/README.md) (optional archive; read only relevant guidance).
- [Toolkit status and boundaries](../../../docs/TOOLKIT.md).


## Implemented toolkit option
```dart
KayanMesh(a: a, b: b, c: c, child: child)
```
See packages/kayan_effects/shaders/kayan_mesh.frag. This is a gradient runtime effect, not physical refraction.

