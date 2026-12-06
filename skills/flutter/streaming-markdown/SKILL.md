---
name: streaming-markdown
description: Streaming Markdown. Use for Flutter streaming markdown implementation, review, and testing.
---

# Streaming Markdown

## Implementation procedure
1. Inspect the host app's architecture, existing components, theme, and dependencies. Preserve business logic and branding.
2. Buffer incomplete fenced blocks, sanitize links, render selectable content; choose vetted Markdown parser if required.
3. Integrate the smallest applicable implementation. Keep host state and async effects outside presentation widgets.
4. Verify the acceptance test below before reporting success.

## Implementation reference
Read [kayan_ai_ui source](../../../packages/kayan_ai_ui/lib/kayan_ai_ui.dart) before use. The following is a usage/API fragment, not a standalone app; identifiers not defined here belong to the host.

```dart
KayanStreamingMarkdown(text: text, streaming: pending, onOpenLink: confirmAndOpenHttps)
```

Do not claim features unsupported by this package; when the fragment references a Flutter SDK or external API, verify its version and implement the missing host integration. Use the [catalog](../../../catalogs/flutter-libraries.json) to select external dependencies only when needed.

## Acceptance and verification
- Test partial code fence and malicious link; the renderer buffers open fences while streaming, blocks automatic image requests and delegates HTTPS navigation to the host.
- Run flutter analyze and the relevant widget tests. Test Arabic RTL and LTR, dark/light, increased text scale, keyboard/focus, and reduced motion as applicable.
- Keep interaction and accessibility intact; no fabricated test results. For GPU/animation changes, record profile-mode device measurements.

## Sources
- [Official Flutter agent references](../../../upstream/flutter-agent-plugins/README.md) (optional archive; read only relevant guidance).
- [Toolkit status and boundaries](../../../docs/TOOLKIT.md).

