# Upstream issue audit

Baseline audited on 2026-09-09 against the fork baseline `eba0c4a0a532223c9f8ea2a129ec967710d98ad9` (5.0.0). The GitHub API returned **34 open issues** for [gskinner/flutter_animate](https://github.com/gskinner/flutter_animate/issues) and **0 open issues** for [Hensell/flutter_animate_plus](https://github.com/Hensell/flutter_animate_plus/issues). This inventory covers every open issue returned at audit time, including feature requests; it does not imply every historical closed issue has been checked.

The table records the **baseline assessment**, so it remains useful after fixes land. “Inspection” means source-level evidence, not an executed reproduction. “Unverified” means device, browser, preview tooling, or a fuller reproducer is still needed. Regression-test results for the update should be read alongside this baseline; upstream issues remain open independently of fixes in this fork.

## Current issue-by-issue refresh — 2026-09-10

A fresh GitHub API read returned the same **34 open upstream issues**, **0 open fork issues**, and **14 open upstream PRs**. Every issue body was reread and compared with the baseline assessment and current library sources; relevant report comments were also retrieved. The table includes the authorized third-batch work on #136, #148 and #84: AnimatePresence and SpringAdapter are implemented, and the example includes an About page with project links. Third-batch full suites pass **239 package tests and 51 example tests on each of Flutter 3.47.2 and 3.41.4**, with clean analysis and regenerated media. Final independent review found no actionable issues (confidence 0.72); final Android/web builds passed. The package dry run reported one modified-Git-files warning. The demo is publicly deployed at [animate.hensell.dev](https://animate.hensell.dev/), with active domain validation and successful HTTPS browser verification. See [current release validation](release-validation.md#third-batch-presence-springs-and-public-demo).

The **completed second-batch snapshot** added #6, #127, #163 and #105. It passed 203 package tests and 39 example tests on both supported SDKs, with clean analysis on both. Independent review found no actionable issues (confidence 0.78), Android/web release builds passed, and its three new demos completed physical Android and Codex In-app Browser QA. Packaging had one warning only for 51 modified Git files; private/build outputs were excluded. These results are historical evidence for that snapshot, not fresh validation of third-batch changes.

The completed **previous sliver snapshot** passed 149 stable package tests and 32 example tests, plus 25 minimum-SDK sliver tests and 5 recipe tests with clean analysis. Its independent review, physical list/grid entrance, scrolling, Replay, media recapture and package dry run were completed. The only packaging warning was the modified Git working tree. Inspector service attribution and selection were verified for #64, without visually inspecting the graphical DevTools interface. These results and the earlier 77-test/6-example results are historical evidence, not fresh validation of the further API changes.

| Issue | Current classification | Current fork status |
| --- | --- | --- |
| #165 | Not reproduced on current SDK | The real Flutter 3.47.2 Widget Previewer rendered baseline, import-only, fade, null shader and active shader previews. No import patch is justified by this reproduction. |
| #163 | Implemented opt-in first-frame behavior | preRenderZeroDuration shows final effect values on the first frame only for eligible automatic timelines whose total duration and initial delay are zero. Playback and callbacks remain deferred. The time-zero callback on a zero-total-duration timeline is also corrected. Explicit controls retain their state; general zero-delay scheduling is unchanged. |
| #155 | Fixed lifecycle bug | Animation wrappers avoid persistent listeners. Optional reverse curves now attach status listeners only while consumed and release them on removal; SDK comparison and lifecycle tests cover this. |
| #152 | Fixed callback ordering bug | Synchronous completion is delivered after onPlay, with zero-duration regressions. |
| #150 | Fixed warnings/playback bug | Removed misleading paused-state warnings; dynamic autoPlay start/stop and callback behavior are tested. |
| #149 | Rendering mitigation, not universal fix | filterQuality is optional on all scale variants. Native-reference/filter comparison ran on Samsung in profile mode with recorded timing percentiles and a 24-second motion capture. Results and limits are in release validation; elimination of jitter across devices is not proven. |
| #148 | Implemented spring adapter | SpringAdapter drives Animate with Flutter SpringSimulation, a mutable target and optional initialValue. Retargeting preserves visible position/velocity; progress is clamped to 0–1 and clipped plateaus expose zero velocity. Direction, reduced motion, single attachment and cleanup are tested. Oscillating timeline callbacks are not event-once semantics; forward settlement uses onComplete. |
| #145 | Fixed lifecycle bug | Delayed work is cancelled on disposal and controller subscriptions detach correctly. |
| #144 | Verified usage solution | The seven-button interrupted-close sequence is reproduced. Explicit value reset on opening restores the stagger; target continues to use its existing timeline. |
| #140 | Compatibility validation | Minimum and target SDK checks, platform builds and their precise evidence are in release-validation.md. This is not a claim about every browser/device. |
| #136 | Implemented presence API | AnimatePresence owns separate cancellable enter/exit delays, retains the last visible child through exit, and continues from current progress on interruption. A read-only animation builder supports native transitions or Animate through AnimationAdapter. Input, focus and semantics are excluded while exiting or at zero; reduced motion settles immediately. Regular Animate timing stays unchanged. |
| #131 | Example integration | Persistent owner-held identities keep lazy items from replaying after remount. Visibility and scroll-away/back tests pass. |
| #127 | Implemented compatible initialization result | onInit accepts existing void callbacks and explicit bool returns through AnimateInitCallback. Only bool results override initial autoplay; null, non-bool values and Futures are ignored. Previously ignored bool returns now affect playback; initialization-only callbacks should omit incidental bool returns. Explicit autoPlay changes replace the initial decision; targets, adapters and manual control remain independent. |
| #119 | Implemented native integration | AnimationAdapter connects effect chains to AnimatedSwitcher while Flutter retains outgoing children and handles rapid keyed replacements. |
| #106 | Example integration | visibility_detector triggers a card at 20% geometric visibility; reduced motion stays static. Dependency is limited to example. |
| #105 | Implemented idle-repeat adapter; effect-delay scope unchanged | RepeatAdapter uses cancellable timers between controller runs, with finite counts and reverse support. Its focused tests verify idle waits and lifecycle. Android profile evidence still confirms active tickers during Effect.delay; no global optimization of those shared timeline intervals is claimed. |
| #101 | Tested usage solution | padding:0 preserves the exact 86px layout in the reproduction. Default shimmer padding stays unchanged. |
| #95 | Implemented feature | reverseCurve is available and inherited across effects, with SDK-compatible direction behavior and lifecycle tests. |
| #84 | Published demo verified | The live example is hosted at [animate.hensell.dev](https://animate.hensell.dev/) on Cloudflare Pages. Domain validation is active and HTTPS browser access is verified, including About at 390×844 with portfolio/support links and desktop Visual. The final centered recipe cards were verified publicly in Chrome after redeployment; 12 recipe tests passed on both SDKs. Earlier IAB five-section checks describe the first deployment. CLI probes returned 403/1010; no remote-hash or CLI HTTP success is claimed. Package publication is separate. |
| #78 | Historical renderer / current validation | The HTML renderer is outside the supported SDK range. Modern CanvasKit browser evidence is recorded separately; historical HTML/mobile-iOS failures are not declared fixed. |
| #69 | Implemented feature | AnimateDefaults supplies nested duration, effect delay and curve defaults, with state-local resolution and controller-preserving updates. |
| #68 | Implemented feature | SizeEffect/FractionalSizeEffect and size/width/height/Pct extensions animate layout; constraints, untouched axes, overflow hit boundaries and changing hit regions are tested. |
| #64 | Implemented and service-verified annotation | Widget.animate has @widgetFactory. In a real Flutter 3.47.2 debug session, Inspector queries attributed Animate to the local .animate() factory call, and selection returned the same source location. Graphical DevTools presentation was not visually inspected. |
| #60 | Partially existing / deferred by user | Reusable effects and composition are available. JSON factories and a state machine are explicitly outside this delivery. |
| #54 | Tested usage solution | A single reversed fade handles fade-out/fade-in. Independently nested fades retain their terminal opacities by design. |
| #46 | Documented native solution | The recipe guide explains RepaintBoundary placement and cost. No redundant convenience flag or universal speedup claim. |
| #34 | Implemented catalog | 24 named directional fade/slide/flip/zoom/bounce presets with declarative and extension syntax. Compound presets reuse base effects. |
| #31 | Implemented declarative variants | 25 existing shorthand variants gain named declarative classes, plus the 24 new presets. API and rendering equivalence tests cover the catalog. |
| #30 | Implemented Fade and Move scope | SliverFadeEffect and SliverMoveEffect compose on whole sliver lists/grids through Animate/AnimateList. Tests cover stagger, geometry, axis/reverse/RTL, hit and semantic transforms, clipping, lazy re-entry and lifecycle on both SDKs. Physical entrance, footer scrolling and Replay were verified; independent review is clean. Other sliver effects are outside this initial scope. |
| #29 | Tested retaining-parent solution | AnimatedSwitcher plus AnimationAdapter, or DelayedPresence, keeps outgoing content mounted through exit. Already unmounted content cannot keep painting. |
| #27 | Implemented feature | ValueNotifierAdapter.transformer applies on attachment and updates, validates finite output, and clamps before direction filtering. |
| #26 | Implemented helper | ScrollAdapter.getPosition resolves a laid-out anchor through nearest viewport geometry, including horizontal scroll and stable offsets while scrolling. |
| #25 | Fixed unbounded-range bug | Preserves existing progress when endpoints are unresolved/non-finite; finite explicit ranges work in an unbounded ListView.builder reproduction. |
| #6 | Implemented bounded implicit API | ImplicitAnimate / animateImplicitly independently retarget exactly FadeEffect, ScaleEffect, SlideEffect and MoveEffect from their displayed values. Begin is mount-only; stable keys retain progress. Delays cancel, reduced motion settles immediately, and unsupported types/configuration are rejected. Regular Animate keeps its existing timeline semantics. |

### Preview and web investigation limits

For [#165](https://github.com/gskinner/flutter_animate/issues/165), the actual Flutter 3.47.2 Widget Previewer was run in an isolated project and inspected in Chrome. Baseline, import-only, fade, null shader and active shader cases all rendered. The report's import failure is not reproduced on this configuration. The [previewer documentation](https://docs.flutter.dev/tools/widget-previewer) still defines its supported environment; this result does not prove all historical preview-tool versions work.

For [#78](https://github.com/gskinner/flutter_animate/issues/78), the original Flutter 3.7.5 report and maintainer follow-ups concern HTML rendering, including iOS shimmer/follow-path problems. Flutter's [HTML-renderer removal announcement](https://groups.google.com/g/flutter-announce/c/fngDlrI-nvY) means that exact renderer is outside this fork's Flutter >=3.41.4 support range. However, a [later comment reports CanvasKit/ColorEffect failures on macOS Chrome and Safari](https://github.com/gskinner/flutter_animate/issues/78#issuecomment-1607039402). The original HTML path is historical. A current Flutter 3.47.2 CanvasKit release probe visibly rendered color, shimmer, blur and shader samples in Chrome 153.0.8010.36 on macOS. Safari 26.6.2 displayed a blank page for both that probe and a separate Flutter-only baseline with no package animation import or shader loading. Safari therefore remains unvalidated; the package is not necessary for the observed blank output, and no specific engine cause is established. The current follow-path catalog sample was also visible in desktop Chrome 153 and Chrome 152 on Android. The Android browser capture shows different visible positions and rotations at 0.5, 1.5 and 2.5 seconds. This verifies the modern sample, not the historical HTML/mobile-iOS report. A separate native Android profile comparison records scale/filter timing and motion with its own limits; it does not substitute for browser evidence.

The further Safari investigation reused the Flutter-only baseline and effect probe. Engine startup and `flutter-first-frame` completed even on blank observations; CanvasKit and fonts loaded without recorded JavaScript errors. The baseline appeared once, then remained blank on subsequent attempts, including a forced CPU CanvasKit control. This is intermittent visual output, not stable Safari validation or proof of a GPU, WebKit, Flutter or package root cause. No rendering patch follows from it. For #149, source comparison still routes the library values to Flutter's native Transform.scale path; optional filtering remains a tradeoff, without a universal jitter fix or a new statistical performance claim.

## Bugs and behavioral reports

| Issue | Symptom | Baseline fork assessment and evidence |
| --- | --- | --- |
| [#145](https://github.com/gskinner/flutter_animate/issues/145) | Delayed animation starts after disposal. | **Applies; inspection, high priority.** `Animate._restart` schedules `Future.delayed`; calling `ignore()` in `dispose` does not cancel its callback. `_play` has no mounted guard and can call `forward` on a disposed controller. |
| [#155](https://github.com/gskinner/flutter_animate/issues/155) | `CurvedAnimation` objects are not disposed. | **Applies; inspection, high priority.** `EffectEntry.buildAnimation` creates a new `CurvedAnimation` on each build without lifecycle ownership or disposal. Rebuilding against a surviving external controller can accumulate status listeners. |
| [#25](https://github.com/gskinner/flutter_animate/issues/25) | Unbounded scrolling is not handled. | **Applies; inspection, high priority.** `ScrollAdapter._getValue` divides by `maxPx - minPx` without finite/zero-span validation. An empty scroll range can also produce NaN. Related discovery: explicit `begin: 0` is interpreted relative to the maximum because `_getPx` checks `<= 0`. |
| [#150](https://github.com/gskinner/flutter_animate/issues/150) | Warnings when using `autoPlay` as a state flag. | **Applies; inspection.** Constructor warnings are unconditional in debug for the described argument combinations; no public warning toggle exists. More significantly, `didUpdateWidget` does not respond to an `autoPlay` change, so toggling it alone does not reliably start/stop playback. |
| [#152](https://github.com/gskinner/flutter_animate/issues/152) | Zero-duration `onComplete` runs before `onPlay`. | **Applies; inspection.** `_play` calls `forward` before `onPlay`; completion may happen synchronously. Related fork defect: zero total duration is divided into effect bounds in `EffectEntry.buildAnimation`, yielding NaN interval values. Callback ordering must preserve the ability to stop playback from `onPlay`. |
| [#163](https://github.com/gskinner/flutter_animate/issues/163) | Zero-delay animation starts one event-loop tick late. | **Applies; inspection.** `_restart` always uses `Future.delayed`, including `Duration.zero`. Any synchronous-start change needs callback-order and initial-frame regression coverage. |
| [#144](https://github.com/gskinner/flutter_animate/issues/144) | Stagger differs on repeated target changes. | **Applies as current timing semantics; inspection, exact reported sequence not reproduced.** Global `Animate.delay` is only scheduled by `_restart`; target updates call `_play` directly. Effect delays are positions on the shared timeline and therefore reverse with it. Do not promise fresh per-direction delays on every target update. |
| [#101](https://github.com/gskinner/flutter_animate/issues/101) | Shimmer increases dimensions by one pixel. | **Applies by documented design; inspection.** `ShimmerEffect.defaultPadding` is 0.5 on every edge. `padding: 0` already disables this. Changing the default would alter existing layout/antialiasing behavior. |
| [#54](https://github.com/gskinner/flutter_animate/issues/54) | `.fadeOut().then().fadeIn()` remains invisible. | **Applies by documented composition semantics; inspection.** Each fade wraps the child in its own `FadeTransition`; the first stays at opacity zero. `Animate` class documentation explicitly explains this. Use separate animation stages (`swap`) or reverse a single fade controller. |
| [#105](https://github.com/gskinner/flutter_animate/issues/105) | Effect delays continue scheduling frames. | **Applies architecturally; inspection, no performance measurement.** Effect delay contributes to the active controller timeline; repeating a delayed shimmer keeps its ticker active during that interval. Global `Animate.delay` is different: it waits before starting the controller. |
| [#149](https://github.com/gskinner/flutter_animate/issues/149) | Scaled text jitters. | **Unverified visually; missing mitigation by inspection.** `ScaleEffect` uses `Transform.scale` without exposing `filterQuality`. Upstream comments reference a proposed fix. A filtering option can offer a rendering tradeoff, but passing a widget test does not prove physical-device text jitter is eliminated. |
| [#165](https://github.com/gskinner/flutter_animate/issues/165) | Import breaks Flutter Widget Preview. | **Unverified.** The report has no minimal project or error log. The main barrel exports shader support, which imports `dart:ui`/`flutter_shaders`; this is an investigation lead, not proof of the cause. Requires the actual Widget Preview environment. |
| [#78](https://github.com/gskinner/flutter_animate/issues/78) | Effects disappear on mobile web with HTML renderer. | **Unverified historical renderer report.** Original report uses Flutter 3.7.5; fork minimum is Flutter 3.41.4. A later comment also reports CanvasKit/ColorEffect failures on macOS. `ShimmerEffect` still contains its legacy warning. Modern web compilation alone cannot validate the reported mobile rendering behavior. |
| [#140](https://github.com/gskinner/flutter_animate/issues/140) | Request newer Flutter/web support. | **Partially addressed before this audit.** Fork baseline already requires Flutter >=3.41.4 / Dart ^3.11.1 and uses newer color/matrix APIs. This is a broad request without a concrete failing example; support should be backed by analysis, tests, and example web compilation. |

## Feature requests and usage questions

These are tracked separately from defects; absence of a requested feature is not a reproduced bug.

| Issue | Requested capability | Baseline fork assessment and evidence |
| --- | --- | --- |
| [#64](https://github.com/gskinner/flutter_animate/issues/64) | Inspector `@widgetFactory` annotation. | **Missing; inspection.** `AnimateWidgetExtensions.animate` is unannotated. Small compatible improvement with the fork's current SDK minimum. |
| [#27](https://github.com/gskinner/flutter_animate/issues/27) | Transform `ValueNotifierAdapter` values. | **Missing; inspection.** Adapter reads `notifier.value` directly both initially and on updates. Optional transformer must cover both paths. |
| [#148](https://github.com/gskinner/flutter_animate/issues/148) | Spring/simulation-based playback. | **No dedicated API; inspection.** An externally managed controller offers an integration route; a first-class simulation API needs explicit bounds and interruption semantics. |
| [#136](https://github.com/gskinner/flutter_animate/issues/136) | Different enter and exit delays. | **No separate directional-delay API; inspection.** `Animate` exposes one delay and one effect timeline. External scheduling/controller management is needed for the exact request. |
| [#131](https://github.com/gskinner/flutter_animate/issues/131) | Animate each list item only on first appearance. | **Missing automatic visibility policy; inspection.** `AnimateList` handles intervals, not visibility history. Lazy list construction alone does not implement a persistent once-only policy. |
| [#106](https://github.com/gskinner/flutter_animate/issues/106) | Play only when inside the viewport. | **Missing automatic visibility trigger; inspection.** Existing `ScrollAdapter` maps pixel ranges to progress; it does not observe widget visibility. |
| [#127](https://github.com/gskinner/flutter_animate/issues/127) | Allow `onInit` return value to suppress autoplay. | **Missing; inspection.** `AnimateCallback` returns `void`. Existing explicit `autoPlay: false` and manual controller control remain available. |
| [#119](https://github.com/gskinner/flutter_animate/issues/119) | An `AnimatedSwitcher` equivalent. | **Missing dedicated component; inspection.** `SwapEffect` is timeline-driven; it is not a full incoming/outgoing-child lifecycle manager. Use Flutter `AnimatedSwitcher` where required. |
| [#95](https://github.com/gskinner/flutter_animate/issues/95) | Per-effect `reverseCurve`. | **Missing; inspection.** `Effect` and `EffectEntry` only accept one curve. Any addition needs all effect constructors/extensions and lifecycle behavior covered. |
| [#84](https://github.com/gskinner/flutter_animate/issues/84) | Published web demo link. | **Documentation/distribution request.** Local example sources exist; a public live deployment is a separate release task. A locally compiled demo does not count as published hosting. |
| [#69](https://github.com/gskinner/flutter_animate/issues/69) | Tree-scoped inherited animation defaults. | **Missing; inspection.** Defaults are static properties on `Animate`, not an `InheritedWidget`. |
| [#68](https://github.com/gskinner/flutter_animate/issues/68) | Absolute/fractional size tweens. | **Missing dedicated effects; inspection.** Scale changes painting, not layout dimensions. `CustomEffect` can build size widgets, but does not supply the requested convenience API. |
| [#60](https://github.com/gskinner/flutter_animate/issues/60) | Serialization, factories, dynamic effects, state machine, reusable patterns. | **Partially available; inspection.** Reusable immutable effects and `EffectList` provide patterns; JSON serialization, a state-machine engine, and JSON factories are absent. Individual proposals need separate specifications. |
| [#46](https://github.com/gskinner/flutter_animate/issues/46) | Optional automatic `RepaintBoundary`. | **No dedicated flag; inspection.** Callers can already wrap the appropriate child explicitly in Flutter `RepaintBoundary`. Performance benefits depend on which subtree repaints. |
| [#34](https://github.com/gskinner/flutter_animate/issues/34) | Additional named presets. | **Partially available; inspection.** Existing fade/slide/scale variations and `EffectList` compose effects; the full requested catalog is absent. |
| [#31](https://github.com/gskinner/flutter_animate/issues/31) | Equivalent declarative classes for every extension preset. | **Missing uniform preset architecture; inspection.** Variations such as `fadeIn()` still construct parameterized base effects; no matching `FadeInEffect` class. |
| [#30](https://github.com/gskinner/flutter_animate/issues/30) | Animate slivers directly. | **No general sliver effect support; inspection.** Box-oriented transition wrappers are unsuitable for sliver render objects. Animating box children built by sliver delegates is a distinct supported composition. |
| [#29](https://github.com/gskinner/flutter_animate/issues/29) | Animate a widget when unmounted. | **No automatic exit lifecycle; inspection.** A removed widget cannot continue painting. A parent such as `AnimatedSwitcher` must retain it through its exit animation. |
| [#26](https://github.com/gskinner/flutter_animate/issues/26) | ScrollAdapter bounds relative to widget position. | **Missing helper; inspection.** Bounds accept pixel values; no widget-anchor resolver is exported. |
| [#6](https://github.com/gskinner/flutter_animate/issues/6) | Implicit animation when effect `end` changes. | **Missing requested semantics; inspection.** The target API drives a stable timeline; changing effect endpoints is not a `TweenAnimationBuilder`-style transition from the previous endpoint. |

## Additional baseline findings

Source inspection also found that external controller status listeners are not removed when an `Animate` instance switches controller or is disposed. An external controller remains caller-owned and must never be disposed by the widget, but widget-owned listeners must be detached. Replacing an external controller with an internal controller also deserves a widget lifecycle regression test because ticker-provider reuse can be sensitive to controller replacement.

Recommended release priority: delayed-play/controller lifecycle, effect animation lifecycle and zero-duration handling, invalid adapter ranges, then compatible developer-experience and rendering options. Keep the feature backlog and device-specific limitations visible instead of reporting all upstream issues as fixed.

## How to refresh the inventory

```sh
gh issue list -R gskinner/flutter_animate --state open --limit 200 --json number,title,url,body
gh issue list -R Hensell/flutter_animate_plus --state open --limit 200 --json number,title,url,body
```

Issue bodies and selected recent comments were retrieved through GitHub's API. Counts describe the snapshot above, not a permanent claim about either repository.

## Comparison with open upstream pull requests

The same snapshot returned 14 open upstream PRs. Relevant proposed patches were reviewed to distinguish existing upstream work from new fork work; none were automatically merged or cherry-picked.

| Upstream proposal | Relevance to this update |
| --- | --- |
| [#166 — effect animation disposal](https://github.com/gskinner/flutter_animate/pull/166) | Replaces unmanaged `CurvedAnimation` with `controller.drive(CurveTween(...))`. This is the same lifecycle-safe strategy selected for the fork; the fork additionally handles zero-duration intervals. |
| [#161 — delayed playback after disposal](https://github.com/gskinner/flutter_animate/pull/161) and [#151 — pending timer](https://github.com/gskinner/flutter_animate/pull/151) | Propose a mounted guard and avoiding zero-delay timers, respectively. Fork changes use cancellable timers and cancel on state changes/disposal. Avoiding the zero-delay tick is tracked separately as #163. |
| [#156 — scale filtering](https://github.com/gskinner/flutter_animate/pull/156) | Adds `FilterQuality?` to scale constructors and all convenience extensions. This API is a useful opt-in mitigation for #149, not proof that all renderer/device jitter is fixed. |
| [#164 — shimmer tests](https://github.com/gskinner/flutter_animate/pull/164) | Confirms intended default padding and `padding: 0` behavior; useful coverage for #101 without a breaking padding change. |
| [#157 — visibility playback](https://github.com/gskinner/flutter_animate/pull/157), [#147 — size effect](https://github.com/gskinner/flutter_animate/pull/147), [#128 — switch effect](https://github.com/gskinner/flutter_animate/pull/128), [#96 — reverse curve](https://github.com/gskinner/flutter_animate/pull/96), [#47 — repaint boundary](https://github.com/gskinner/flutter_animate/pull/47) | Broader optional APIs remain separate backlog items; adopting them needs compatibility and behavioral design review. |
| [#38 — tween sequences](https://github.com/gskinner/flutter_animate/pull/38) and [#35 — declarative presets](https://github.com/gskinner/flutter_animate/pull/35) | Alternative composition designs relevant to #54 and #31/#34. They are not required to fix controller lifecycle defects. |
| [#141 — explicit types](https://github.com/gskinner/flutter_animate/pull/141) and [#153 — first](https://github.com/gskinner/flutter_animate/pull/153) | Listed for inventory completeness; no substantive defect claim was inferred from their titles. |

The comment on #64 mentions PR #167, but that PR was **not in the open-PR snapshot**. The fork's `@widgetFactory` annotation is a direct, minimal implementation of the requested inspector metadata; it does not change animation behavior.


## Historical implementation and validation before the further API work

The baseline findings above and this earlier regression snapshot are intentionally preserved. The current table at the top supersedes statuses that subsequently changed. This targeted coverage established these narrower outcomes:

| Area | Updated result | Evidence |
| --- | --- | --- |
| #145 and controller ownership | Delayed playback is cancelled after unmount or superseding target updates; external controllers remain usable and widget-owned status listeners detach on replacement/disposal. Internal/external controller transitions work. | `test/lifecycle_test.dart` (11 targeted widget tests including callback/timing behavior below). |
| #155 | Effect rebuilds no longer accumulate permanent curved-animation status listeners. | `test/effect_animation_lifecycle_test.dart` rebuilds 20 times against a tracked external controller, checks a stable listener count, and checks no listeners remain after unmount. |
| Zero-duration effect bounds | A zero-duration fade evaluates to finite values and completes. Callback ordering is covered separately below; one-tick startup #163 remains. | `test/effect_animation_lifecycle_test.dart`. |
| Scroll adapter edge cases related to #25 | Explicit zero means the scroll start; overscroll is clamped; equal endpoints produce a finite step. | `test/adapters_test.dart`. Infinite-scroll application behavior is not a device/runtime reproduction; finite-endpoint validation is still absent, so #25 remains partial. |
| Adapter lifecycle/timing | Animated adapters use frame time, support detach/reattach, stop scheduling after detach, and finish zero-duration transitions immediately. | `test/adapters_test.dart`. |
| #152 | Synchronous completion is delivered after `onPlay`, producing init → play → complete. The ability to stop or repeat playback from `onPlay` is preserved. | Three cases in `test/lifecycle_test.dart`. |
| #150 | Changing only `autoPlay` now starts/stops an existing animation. Existing constructor warning messages are unchanged. | `test/lifecycle_test.dart`. |
| Initial delay semantics | Initial `target` and `value` now ignore global `Animate.delay`, matching the documented distinction between timeline control and autoplay delay. The general next-tick behavior in #163 is still retained. | Two cases in `test/lifecycle_test.dart`. |
| #149 mitigation | Optional `filterQuality` is forwarded by all scale convenience methods. Default rendering is preserved. | `test/effects/scale_test.dart`; opt-in API propagation is tested, physical-device jitter is not visually verified. |
| Effect subscriptions | Callback/listen/toggle subscriptions belong to their mounted effect widget and detach when removed. | `test/effect_subscription_test.dart` observes a surviving shared external controller after unmount. |
| Finite loops | Finite loops use Flutter's native counted repeat support, resolve the returned future at the endpoint, and leave no delayed playback after disposal. | Two finite-loop cases in `test/effect_subscription_test.dart`. |
| #64 | `Widget.animate()` now carries `@widgetFactory`, enabling inspector factory metadata. `AnimateList` is a list, not a widget factory, so it is not annotated. | Targeted `flutter analyze lib/src/animate.dart` passes; all 5 existing `test/core_test.dart` tests pass. Interactive DevTools tree rendering was not manually verified. |

### Historical follow-up regressions before the further API work

- **#163 reproduced, intentionally retained:** all three cases in `test/zero_delay_test.dart` pass. A zero-duration fade initially paints with opacity 1 and reaches opacity 0 after the timer runs. The compatibility cases verify `init → build → play → complete` and receipt of the time-zero `CallbackEffect` event. An experimental synchronous `_play` removed the initial flash, but moved `onPlay`/`onComplete` before the first build and lost that effect event because its listener had not mounted. The experiment was reverted. This records a compatibility decision, not a fix; upstream also labels the issue `wontfix`.
- **Inherited dependencies in toggle builders:** the review found and corrected stale cached output from `Effect.getToggleBuilder` when inherited data changes without a boolean toggle. `test/effect_builder_dependencies_test.dart` changes `MediaQuery` width from 100 to 200 while reusing the animation builder. It failed before the correction with width 100 instead of 200 and passed afterward. The same test checks that progress within the same toggle interval avoids rebuilding, crossing the threshold rebuilds, and unmount detaches subscriptions. Later full-suite and focused-delta results are recorded in the release validation report.

Rendering reports #149/#165/#78 retain their explicitly limited/unverified status. Feature requests are only complete when their API and validation are recorded; the existence of a proposed upstream PR is not treated as implementation evidence.

## Independent before/after reproduction

A clean `git archive HEAD` of baseline `eba0c4a0a532223c9f8ea2a129ec967710d98ad9` was extracted to a separate temporary directory. Only these four new test files were copied into it: `lifecycle_test.dart`, `effect_animation_lifecycle_test.dart`, `adapters_test.dart`, and `effect_subscription_test.dart`. The opt-in `filterQuality` feature test was excluded because its new named parameter does not exist in the baseline. Both final runs used Flutter **3.47.3**, with separate package metadata for the baseline.

**Identical 20-test selection: baseline 5 passed / 15 failed; updated fork 20 passed / 0 failed.** Logs: [baseline](validation/regressions-baseline.txt), [updated](validation/regressions-updated.txt).

The 15 failing-before/passing-after cases were:

- Delayed playback after unmount with a surviving caller-owned controller (1).
- External-controller callbacks after unmount, stale status listeners after replacement, and internal → external → internal controller changes (3).
- Effect curve status-listener accumulation after rebuilds (1).
- Zero-duration init/play/complete callback ordering (1).
- Initial target/global-delay behavior, initial value/global-delay behavior, and updates to `autoPlay` alone (3).
- Mounted effect subscriptions retained by an external controller (1).
- ScrollAdapter explicit `begin: 0` behavior (1).
- Finite-loop future/endpoint behavior and disposal during a finite loop (2).
- Adapter interpolation using scheduler time and immediate zero-duration adapter transitions (2).

Five tests also passed on the baseline: cancellation after target update, finite zero-duration fade values, `onPlay` stop, `onPlay` repeat, and equal scroll bounds. They provide compatibility/edge-case coverage, **not** independent fail-before evidence. The delayed-disposal test was strengthened to keep a caller-owned controller alive after unmount, exposing the old delayed callback instead of letting `Future.ignore()` hide an exception from a disposed internal controller. This strengthened case fails on the baseline and passes after the fix. The finite zero-duration test did not expose a baseline interval failure under this Flutter version.

The final strengthened 11 lifecycle cases were rerun on Flutter 3.47.3 and all passed; the other nine regression cases also passed in the full 73-test 3.47.3 suite.

Command used in each checkout:

```sh
flutter test test/lifecycle_test.dart test/effect_animation_lifecycle_test.dart test/adapters_test.dart test/effect_subscription_test.dart --reporter expanded
```
