# Release verification
## Device tests still required
The Showcase frame probe is available only in profile mode. Run on a physical device using `flutter run --profile --enable-flutter-gpu` from apps/showcase after generating platform files and applying host permissions described in TOOLKIT.md. Open the motion tab, start the 15-second probe, interact with animations and scroll. Record the reported frame count and build/raster p50/p95/p99 milliseconds. The probe does not infer FPS or certify hardware performance. Repeat with GPU disabled where supported, dark/light, RTL/LTR, 60/120 Hz, and reduced motion. Record device model, OS, renderer, refresh rate and build SHA. Reject insufficient samples and compare p95 with the refresh interval. Test actual microphone permission, deny, record, stop, cancel and background behavior without uploading audio. Physical hardware results are not supplied by CI.

## Skill discovery
The Skills validation job verifies selection of representative skills, file creation for Codex/Claude/Cursor, idempotency and refusal to overwrite local changes. Actual runtime discovery inside installed agents requires a separate local smoke test. Central catalog router lives in KAYANSTOR/kayan-skill.

## License inventory
The License inventory job records resolved external package names, versions and notice file hashes, and fails on missing notice files. This is a completeness inventory, not a legal approval of every dependency or asset. Existing archived sources retain their separate licenses. Review dependency notices and asset provenance before redistributing.

## v1.0.0 gate
Do not tag a production release until all automated checks, approved visual baselines, physical-device performance/accessibility/audio checks and agent discovery have been recorded and reviewed. Until then this is a development preview.
