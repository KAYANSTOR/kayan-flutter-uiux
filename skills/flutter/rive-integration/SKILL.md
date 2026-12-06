---
name: rive-integration
description: Rive integration. Use for Flutter rive integration implementation, review, and testing.
---

# Rive integration

## Implementation procedure
1. Inspect the host app's architecture, existing components, theme, and dependencies. Preserve business logic and branding.
2. Select runtime version from catalog; inspect .riv artboard and state machine names; dispose controllers and provide static fallback.
3. Integrate the smallest applicable implementation. Keep host state and async effects outside presentation widgets.
4. Verify the acceptance test below before reporting success.

## Implementation reference
Read [kayan_motion source](../../../packages/kayan_motion/lib/kayan_motion.dart) before use. The following is a usage/API fragment, not a standalone app; identifiers not defined here belong to the host.

```dart
KayanRiveAsset(asset: 'assets/interactive.riv', label: 'رسم تفاعلي',
  width: 160, height: 120, fallback: const Icon(Icons.image),
  stateMachine: 'Main', active: isVisible)
```

Do not claim features unsupported by this package; when the fragment references a Flutter SDK or external API, verify its version and implement the missing host integration. Use the [catalog](../../../catalogs/flutter-libraries.json) to select external dependencies only when needed.

## Acceptance and verification
- Test missing asset, offline loading and reduced motion; Rive 0.14.11 is integrated; the host supplies a licensed .riv, verified state machine names and an equivalent accessible control.
- Run flutter analyze and the relevant widget tests. Test Arabic RTL and LTR, dark/light, increased text scale, keyboard/focus, and reduced motion as applicable.
- Keep interaction and accessibility intact; no fabricated test results. For GPU/animation changes, record profile-mode device measurements.

## Sources
- [Official Flutter agent references](../../../upstream/flutter-agent-plugins/README.md) (optional archive; read only relevant guidance).
- [Toolkit status and boundaries](../../../docs/TOOLKIT.md).

