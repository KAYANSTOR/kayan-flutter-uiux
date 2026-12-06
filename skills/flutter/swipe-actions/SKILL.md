---
name: swipe-actions
description: Swipe actions. Use for Flutter swipe actions implementation, review, and testing.
---

# Swipe actions

## Implementation procedure
1. Inspect the host app's architecture, existing components, theme, and dependencies. Preserve business logic and branding.
2. Prefer explicit action alternative; use Dismissible with confirmDismiss and stable identity; require confirmation for destructive operation.
3. Integrate the smallest applicable implementation. Keep host state and async effects outside presentation widgets.
4. Verify the acceptance test below before reporting success.

## Implementation reference
Read [kayan_ui source](../../../packages/kayan_ui/lib/kayan_ui.dart) before use. The following is a usage/API fragment, not a standalone app; identifiers not defined here belong to the host.

```dart
Dismissible(key: ValueKey(id), confirmDismiss: confirm, child: child)
```

Do not claim features unsupported by this package; when the fragment references a Flutter SDK or external API, verify its version and implement the missing host integration. Use the [catalog](../../../catalogs/flutter-libraries.json) to select external dependencies only when needed.

## Acceptance and verification
- Test RTL direction and cancellation.
- Run flutter analyze and the relevant widget tests. Test Arabic RTL and LTR, dark/light, increased text scale, keyboard/focus, and reduced motion as applicable.
- Keep interaction and accessibility intact; no fabricated test results. For GPU/animation changes, record profile-mode device measurements.

## Sources
- [Official Flutter agent references](../../../upstream/flutter-agent-plugins/README.md) (optional archive; read only relevant guidance).
- [Toolkit status and boundaries](../../../docs/TOOLKIT.md).


## Implemented toolkit option
```dart
KayanSwipeConfirm(label: 'اسحب', confirmLabel: 'تأكيد', onConfirm: confirm)
```
Explicit button provides accessibility alternative; domain action must handle idempotency and destructive confirmation.

