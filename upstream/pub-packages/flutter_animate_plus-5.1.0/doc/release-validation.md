# 5.1.0 release validation

## Third batch: presence, springs and public demo

The authorized third batch implements `AnimatePresence` (#136), `SpringAdapter`
(#148), and an About page plus public-demo distribution work (#84). The two APIs
are implemented and the example integrations are present. The public demo is
now deployed at [animate.hensell.dev](https://animate.hensell.dev/) on Cloudflare Pages.

| Area | Confirmed third-batch evidence | Scope |
| --- | --- | --- |
| Presence | **17 focused package tests passed** | Independent directional delays, interruption, retained child identity, read-only animation builder, input/focus/semantics, timing validation, reduced motion and cleanup. |
| Springs | **19 focused package tests passed**; focused analysis clean | Flutter physics samples, retarget position/velocity, bounded progress, interior destinations and reverse curves, single attachment, reentrancy, lifecycle and reduced motion. |
| About | **11 focused example tests passed** | About navigation and project links, including responsive and accessibility behavior. |
| Full package suite | **239 passed on each of Flutter 3.47.2 and 3.41.4** | Current third-batch package snapshot. |
| Full example suite | **51 passed on each of Flutter 3.47.2 and 3.41.4** | Includes 12 migrated playback-recipe cases and the About page; focused selections overlap this total. |
| Analysis | **Clean on both SDKs** | Stable: 3.6 seconds. Minimum package/example: 18.0 / 13.4 seconds. |

The [presence guide](animate-presence.md) defines one retained box child and
independent timing. The [spring guide](spring-adapter.md) defines bounded progress,
exclusive controller ownership and exact target settlement. A spring can
oscillate, so CallbackEffect's loop heuristics do not provide event-once behavior;
use forward completion or application state for such actions. These additions do
not broaden regular Animate's directional-delay behavior or provide unbounded
spring overshoot.

The current media harness passed **1 capture test in 9 seconds**, and inspection
of the generated media found no issue. The four GIFs are **600×780 at 20 fps**:

| GIF | Frames | Duration | Bytes |
| --- | --- | --- | --- |
| Overview | 72 | 3.6 seconds | 442,666 |
| Effects | 60 | 3 seconds | 290,233 |
| Visual | 280 | 14 seconds | 3,175,733 |
| Adapters | 60 | 3 seconds | 436,079 |

The PNGs are Overview **1100×900 / 112,871 bytes**, Effects **1100×900 / 114,955
bytes**, Visual **390×844 / 58,899 bytes**, and Adapters **390×844 / 60,758 bytes**,
for **347,483 bytes** total.

Minimum-SDK validation ran in an isolated copy with its own dependency
resolution. Its 138 checked source files matched the current snapshot. The 12
playback-recipe cases are included in the full example suite; the earlier focused
11-case recipe run describes the selection before the final regression was added.

The final independent review completed with **no accepted/actionable findings**,
assessment “patch is correct” and confidence **0.72**. The initial third-batch web release build
completed in **54.9 seconds**, producing 41 files in `build/web-demo`, with all
expected assets present and a largest file of approximately 7.3 MB. An earlier
incomplete incremental output was regenerated and is not the deployment artifact.
The Android release build passed in **55.8 seconds**, producing a **17.6 MB APK**.
It reported upcoming Flutter support deprecations for the project's Gradle, AGP
and Kotlin versions; these were warnings, not build errors. No unrelated build
system migration was made.

Current web QA in the Codex In-app Browser inspected About at **1280px desktop
width and 390×844**, including its icons and links. The presence/spring route
passed visible Show/Hide and interruption checks. These observations apply to
the inspected web flows; the physical-device results in older sections remain
historical.

The package dry run produced an approximately **4 MB** archive and exited **65**
with **one warning: 62 checked-in files modified in Git**. No other package
validation warning was reported. Package publication is not part of the
authorized demo deployment.

Logs: [stable package](validation/third-package-stable-2026-09-10.txt),
[stable example](validation/third-example-stable-2026-09-10.txt),
[stable analysis](validation/third-analyze-stable-2026-09-10.txt),
[minimum package](validation/third-minimum-package-tests-2026-09-10.txt),
[minimum example](validation/third-minimum-example-tests-2026-09-10.txt),
[minimum package analysis](validation/third-minimum-root-analyze-2026-09-10.txt),
[minimum example analysis](validation/third-minimum-example-analyze-2026-09-10.txt),
[review](validation/third-review-2026-09-10.txt),
[Android build](validation/third-android-build-2026-09-10.txt),
[web build](validation/third-web-build-2026-09-10.txt), and
[package dry run](validation/third-publish-dry-run-2026-09-10.txt).
Local filesystem paths are redacted from these public copies.

### Public deployment verification

The demo was deployed to [animate.hensell.dev](https://animate.hensell.dev/).
Cloudflare's custom-domain API reported status, verification and validation as
active. The public HTTPS address loaded in the Codex In-app Browser. About was
visually correct at **390×844**, with the real [portfolio](https://hensell.dev)
and [Ko-fi](https://ko-fi.com/hensell) links. Desktop Visual rendered its icons
and effects correctly. All five sections were inspected in this first public
deployment, and its fresh browser console check returned no warnings or errors.

Command-line HTTP probes returned **403/1010**. These results do not establish
successful CLI HTTP access or remote asset-hash equality; deployment verification
uses the observed public browser session and domain status. See the
[deployment guide](web-deployment.md) for the build and hosting procedure.

Public QA subsequently found left-edge text clipping in the Spring scale and
Selection scale recipe cards. Two outer `Center` widgets corrected their layout
without changing the APIs. After the correction, **12 recipe tests passed on
Flutter 3.47.2 and 12 on Flutter 3.41.4**. A focused review found no issue in the
two layout changes. The earlier 239/51 full-suite results validate the finalized
APIs before this layout-only delta; the recipe runs validate the delta.

A fresh final web build completed in **19.1 seconds**, producing all **41 files**
in `build/web-demo-final`. It was deployed successfully to the production domain.
Chrome at [animate.hensell.dev](https://animate.hensell.dev/) confirmed that
**Spring scale** and **Selection scale** text remained centered and complete
when selected. The earlier IAB session still displayed previous content; the cause was not
isolated to cache or propagation. Its five-tab checks are not claimed as
verification of this final deployment. The Android
build recorded above also predates this final web recipe-layout adjustment.

Final delta logs: [stable recipes](validation/third-recipe-final-layout-stable-2026-09-10.txt),
[minimum recipes](validation/third-recipe-final-layout-minimum-2026-09-10.txt), and
[fresh web build](validation/third-web-build-final-layout-2026-09-10.txt).

The third-batch implementation, validation and public-demo delivery are complete
within the recorded scope. No package publication or external issue changes
are claimed. The 203/39 and 149/32 results below remain separate historical
snapshots and do not replace the current evidence above.

## Further issue work

Further local issue work followed the completed sliver snapshot. Four additions are now implemented: bounded implicit endpoints (#6), bool initialization results (#127), optional zero-duration first-frame rendering (#163), and idle-repeat pauses (#105). This is the **historical completed second-batch snapshot (203/39)**; the third-batch status is above and the 149/32 results below describe the preceding sliver snapshot.

| Area | Executed focused evidence on Flutter 3.47.2 | Scope |
| --- | --- | --- |
| Implicit endpoints | **16 package tests and 3 recipe tests passed**; both focused analyses clean | Independent Fade/Scale/Slide/Move clocks, interruption, timing inheritance, cancelled waits, key identity, validation, hit testing/semantics, cleanup and reduced motion; recipe interaction at 320×640 and 390×844. |
| Initialization decision | **28-test selection passed** | Selection includes initialization-result behavior and related lifecycle/defaults/list compatibility; it is not a new full-suite total. Existing void callbacks remain accepted; only exact bool results override autoplay. |
| First-frame behavior | **18-test selection passed** | Initial-frame and callback selection: opt-in zero-total-duration automatic rendering, deferred callbacks, explicit controls, delay/stagger, curves, unmount and time-zero callback delivery. |
| Idle repeats | **15 adapter tests passed**; focused adapter/recipe analysis clean | Timer-based idle intervals, finite/reverse runs, cancellation, lifecycle, callback crossings and reduced-motion behavior. Recipe tests are included in the subsequently completed full example suites. |

The new APIs are explained in [implicit endpoints](implicit-animation.md),
[startup control](startup-control.md), [first-frame rendering](initial-frame.md)
and [playback recipes](playback-recipes.md). The additions have distinct scopes: implicit endpoints accept exactly four effect types,
preRenderZeroDuration requires eligible automatic playback with zero total
duration and no initial delay, and RepeatAdapter does not make Effect.delay idle.

The full suites subsequently passed on **both Flutter 3.47.2 and 3.41.4**:
**203 package tests and 39 example tests per SDK**. Package/example analysis is clean on both SDKs. The focused selections above overlap these suites and are
not additional tests to add to their totals.

The independent review reported **no accepted/actionable findings**, with
assessment “patch is correct” and confidence 0.78. Current release builds passed:
**Android 18.8 seconds / 17.6 MB APK** and **web 19.2 seconds**. The media-capture
harness passed in 12 seconds. All four GIFs were regenerated with the previous
frame counts, dimensions and durations: Overview 441,466 bytes (3.6 seconds),
Effects 291,378 bytes (3 seconds), Visual 3,175,088 bytes (14 seconds), and
Adapters 431,007 bytes (3 seconds). The updated Overview PNG is 1100×900 and
112,100 bytes; the four PNGs total 344,160 bytes. These are current example
media, separate from private device recordings.

Logs: [stable package](validation/further-package-stable-2026-09-10.txt),
[stable example](validation/further-example-stable-2026-09-10.txt),
[minimum package](validation/further-minimum-package-test-2026-09-10.txt),
[minimum example](validation/further-minimum-example-test-2026-09-10.txt),
[stable analysis](validation/further-analyze-stable-2026-09-10.txt),
[minimum package analysis](validation/further-minimum-root-analyze-2026-09-10.txt),
[minimum example analysis](validation/further-minimum-example-analyze-2026-09-10.txt),
[review](validation/further-review-2026-09-10.txt),
[Android build](validation/further-android-build-2026-09-10.txt) and
[web build](validation/further-web-build-2026-09-10.txt).

Physical QA used the current release APK on a **Samsung SM-S711B, Android 16**:

- Implicit endpoints: rapid tile selection, Dim and Lift controls were exercised.
- Startup controls: disabling the onInit gate retained the initial visual state;
  the first-frame demo showed opacity 1 with pre-render off and 0 with it on.
  Replay was exercised.
- Idle repeats: Pause held pixel-identical content between two captures. Restart
  worked, and the motion recording showed both moving and resting intervals.

The same app process remained alive throughout the recorded checks. Its filtered
runtime log contained no `E/flutter`, `FATAL` or `Exception` entries, and a later
capture showed the app correctly. These observations establish the inspected
flows. Private phone screenshots and recordings are excluded from the public repository.

The current release web build was also served locally and inspected in the
**Codex In-app Browser at 1280×720**. All three demos opened: Tile 2 → Dim → Lift
→ Tile 3 left both implicit controls enabled; disabling startup playback retained
the initial state; pre-render off showed first opacity 1 and pre-render on plus
Replay showed 0. Repeat Pause → Restart → Pause produced the corresponding state
text. Inspected screenshots showed no visible overflow, and the browser developer
log query returned no warning/error entries. This check is not attributed to
Chrome or Safari. See the [UI QA record](validation/further-ui-qa-2026-09-10.txt).

The final package dry run produced an approximately **4 MB** archive and exited
65 with **one warning only: 51 checked-in files modified in Git**. It included
the four GIFs, four PNGs and new APIs/docs; private plans and build outputs were
excluded. There were no other package-validation errors. The final whitespace
check was clean, and the public-doc privacy scan found no private paths or IP
addresses. [Dry-run log](validation/further-publish-dry-run-2026-09-10.txt).

The local verification gates for this further work are complete. This remains
an unpublished local release candidate; no public demo was deployed. The
rendering and deferred-scope limits below remain in force.

For #127, source compatibility includes ordinary typed void callbacks. Bool
results previously ignored now change initial autoplay; initialization-only
callbacks with incidental bool returns must omit those returns to preserve
behavior. See the [migration note](startup-control.md#migrating-callbacks-that-returned-a-bool).

The further Safari diagnostic emitted engine startup and flutter-first-frame
events while its observed surface remained blank. The Flutter-only control
rendered once and then failed again, including with forced CPU CanvasKit; fonts
and engine resources loaded without recorded JavaScript errors. This does not
isolate a GPU, WebKit, Flutter or package cause. Safari remains unvalidated.
The #149 follow-up compared the existing ScaleEffect path with Flutter
Transform.scale source; no new device benchmark or universal jitter fix follows.
The previous Chrome/Android and profile evidence below retains its stated scope.

## Previous completed sliver snapshot — 2026-09-10

This is an unpublished local release candidate. The inventory contains 34 open
upstream issues, with separate outcomes for corrections, optional APIs, tested
usage recipes, rendering limits and deferred requests. It is not a claim that
all 34 requests are fixed. Earlier validation below is retained as history;
its smaller test counts and platform limits describe those earlier snapshots.

### SDK and behavior checks

| Check | Flutter 3.41.4 / Dart 3.11.1 | Flutter 3.47.2 / Dart 3.13.2 |
| --- | --- | --- |
| Full package suite | Previous snapshot: 119 passed, followed by 19 defaults/lifecycle and 8 size checks | Sliver snapshot: **149 passed** |
| Sliver effects selection | **25 passed** | Included in the sliver full suite |
| Example suite | Previous snapshot: 27 passed, followed by **5 sliver-recipe checks** | Sliver full suite: **32 passed** |
| Package and example analysis | Current sliver snapshot: clean | Sliver package and example: clean |

Minimum-SDK validation used an isolated copy with its own lockfiles and package
metadata. The final sliver effects, library tests, recipe and recipe tests matched
the working sources byte for byte. The minimum's targeted runs validate the
changed areas; they are not a newly executed full-package or full-example total.
The example retains 52 catalog demonstrations and adds the separate sliver route.

Logs: [stable package](validation/slivers-full-package-2026-09-10.txt),
[stable example](validation/slivers-full-example-2026-09-10.txt),
[minimum sliver effects](validation/slivers-min-effects-tests-2026-09-10.txt),
[minimum sliver recipe](validation/slivers-min-recipe-tests-2026-09-10.txt),
[minimum package analysis](validation/slivers-min-root-analyze-2026-09-10.txt),
[minimum example analysis](validation/slivers-min-example-analyze-2026-09-10.txt).

The final changes include concurrent `AnimateDefaults`/target updates without
using the old duration, size-effect hit regions during playback, fractional
overflow hit boundaries and tight parent constraints. The example check also
reproduced and fixed disposal of an initially hidden `DelayedPresence`: its
controller now initializes while the state is active. The final minimum-SDK
suite passes the originally failing cases and the new disposal regression.

The tests also cover reverse-curve direction and subscription lifetime,
notifier transformation, unbounded scroll, native switcher retention, visibility
history, delayed entry/exit interaction and semantics, spring interruption,
implicit retargeting, pause/resume, background transitions and reduced motion.
Responsive checks include 320×640, 844×390, 768×1024, desktop navigation at
1024×768, and all five sections at 2× text scale and 320px width.

The final [independent sliver review](validation/slivers-review-2026-09-10.txt)
reported **no accepted/actionable findings** and assessed the patch as correct
(confidence 0.82). The [final stable analysis](validation/slivers-final-analyze-2026-09-10.txt)
and [final example analysis](validation/slivers-final-example-analyze-2026-09-10.txt)
also reported no issues. A separate minimum-SDK source review of sliver ownership,
geometry, pointer transforms and semantics found no actionable defect. These
reviews complement the tests and device checks below; they do not replace them.

### Sliver addition — #30

`SliverFadeEffect` / `sliverFade` and `SliverMoveEffect` / `sliverMove` implement
the requested list/grid section composition through Animate and AnimateList.
The 25 library cases verify stagger timing, geometry at multiple progress values,
physical movement and local pointer coordinates across 16 axis/reverse/RTL/hit-test
combinations, reverse growth, translated hits beyond the original sliver extent,
viewport bounds and lazy re-entry, actual pixel clipping, opacity-zero semantics,
reverse curves, interruption and controller replacement/disposal.

Five recipe cases verify the Overview route, visibly entering list/grid sections
at 320×640 and 390×844, scrolling to the explanatory footer, Replay resetting to
the top and reduced motion leaving static slivers with Replay disabled. The
[sliver guide](slivers.md) explains physical offsets, hit testing, conservative
clipping and the distinction from box effects. This addition does not add other
sliver effect types or alter scroll extents.

The current sliver build completed in **12.0 seconds on Android** (17.5 MB ARM64
release APK) and **13.6 seconds for web release**. The APK installed on the Samsung
SM-S711B and the Sliver animations route opened. A video contact sheet showed the
list and grid entering progressively until visible. Physical scrolling reached
the explanatory footer, which remained legible with no visible overflow. Replay
returned from the footer to the top and visibly replayed Fade + Move; four
progressive frames and the final display were inspected. The filtered app-process
log contained zero `E/flutter`, `FATAL EXCEPTION` or `Unhandled Exception` entries.
The app was left on Sliver animations. Device recordings remain local diagnostic
evidence and are not included with the public media.

Build logs: [Android](validation/slivers-android-build-2026-09-10.txt) and
[web](validation/slivers-web-build-2026-09-10.txt). Final analysis, review and
Overview recapture, package dry run and inspector attribution checks are complete.

### Inspector attribution — #64

An actual Flutter 3.47.2 debug session ran the example in headless Chrome from an
isolated checkout, with DevTools and the VM service available. Flutter Inspector
service queries found the Animate widget attributed to the local `.animate()`
call in `example/lib/demo_playback.dart`, with factory name
`AnimateWidgetExtensions|animate` and `createdByLocalProject: true`.
`setSelectionById` succeeded and `getSelectedWidget` returned the same source
location. This verifies factory attribution and selection through the real
Inspector service. The graphical DevTools interface was not visually inspected;
no claim is made about its displayed tree layout. The temporary debug session
was closed after the check.

### Platform and rendering evidence

| Environment | Executed check and result | Limits |
| --- | --- | --- |
| Chrome 153.0.8010.36, macOS, Flutter 3.47.2 release, CanvasKit | Native Transform.scale reference and all four ScaleEffect filters, both ColorEffect blend samples, shimmer, blur and active shader rendered. Pause retained the samples; captured warning/error query was empty. | Still frames do not measure temporal jitter or filtering cost. A separate current catalog check also displayed follow-path. |
| Safari 26.6.2, macOS, Flutter 3.47.2 release, CanvasKit | Both the effect probe and a Flutter-only baseline displayed a blank page; an ordinary HTML control rendered. The baseline imports no package animation API and loads no shader. | Safari is not visually validated. The package is not necessary for the locally observed blank output; no specific Flutter/WebKit cause is established. |
| Flutter Widget Preview, 3.47.2, Chrome | Real preview scaffold rendered baseline, import-only, fade, null shader and active shader cards. | #165 was not reproduced in this configuration; the reporter's original SDK/IDE environment remains unidentified. |
| Samsung SM-S711B, Android 16 / API 36, Flutter 3.47.2 profile, Impeller/Vulkan | One-second frame/activity observations for static content, initial delay, effect delay and repeated effect delay. | Activity counts below are not an FPS benchmark. |
| Chrome 152, Samsung Android 16, Flutter 3.47.2 release, CanvasKit | Searching `follow` selected the one follow-path catalog result. A six-second recording showed visible motion and rotation; inspected frames at 0.5, 1.5 and 2.5 seconds show different positions and orientations. | This validates this modern Android browser sample, not historical HTML or mobile iOS. |
| Flutter 3.47.2 release builds | Current web build completed in 14.4 seconds and Android ARM64 release in 12.3 seconds (17.4 MB APK), after the recipe and semantic-label changes. The APK installed and completed the native UI checks below. | These checks cover the observed flows and device, not every platform. |

For #105, the static baseline recorded **2 delivered frames / 0 controller
notifications**, initial `Animate.delay` **0/0**, effect delay **117/120**, and
repeated effect delay **117/120** in one-second windows. This confirms that an
effect delay remains part of an active timeline. The tested `IdleShimmer` recipe
uses a cancellable Timer between completed sweeps and has no scheduled animation
frames during its waiting interval. No global ticker optimization or universal
performance improvement is claimed.

#149 remains a rendering mitigation: `filterQuality` is optional and the
default is unchanged. Native comparison and filtering choices help investigate
a renderer; they do not establish that text jitter disappears everywhere.
The Android debug inspection recorded below is historical. A separate current
profile run on the Samsung SM-S711B / Android 16 / Flutter 3.47.2 / Impeller Vulkan
compared a native transform with all four library filter settings. Each case used
the same text, position, linear curve and scale range 0.7–1.4, with 1,800 ms per
direction, one second of warmup and a three-second collection window.

| Scale case | Delivered frames | Build P50 (µs) | Build P95 (µs) | Raster P50 (µs) | Raster P95 (µs) |
| --- | --- | --- | --- | --- | --- |
| Native Transform.scale | 362 | 688 | 1,319 | 2,285 | 4,711 |
| ScaleEffect, null filter | 349 | 805 | 1,740 | 1,799 | 2,937 |
| ScaleEffect, low | 351 | 845 | 1,429 | 2,059 | 3,238 |
| ScaleEffect, medium | 351 | 860 | 1,479 | 2,270 | 3,674 |
| ScaleEffect, high | 364 | 913 | 1,388 | 2,398 | 3,324 |

These are observations from **one sequential pass with screen recording active**,
not a statistically established performance ranking. Delivered timing counts
are not a visual FPS score. The 24-second recording and text crops were inspected
at five moments per case: every sample remained visible while its scale changed.
This records motion and appearance with the different filters; it does not prove
that jitter is eliminated or establish one preferred filter for all devices.
The default remains unchanged. The [extracted profile records](validation/scale-profile-2026-09-10.txt)
contain the exact measured values without unrelated device logs.

Current build logs: [Android release](validation/android-release-current-2026-09-10.txt)
and [web release](validation/web-current-2026-09-10.txt). The current desktop
Chrome 153 catalog exposed all 52 demos and displayed follow-path. Its
accessibility tree included contextual `View code for …` button names. Search
and Clear showed visible focus; Tab moved from Effects to Playground, and Return
opened Playground. A further Tab focused Copy code; Return produced the
`Code copied` accessibility feedback. This verifies those paths, not every
keyboard or screen-reader interaction.

### Current physical example checks

The current release APK was installed on the Samsung SM-S711B. All five tabs
were captured and visually inspected: text and controls were legible with no
visible overflow in those views. The following interactions were exercised:

- Pause held the main content image unchanged across two seconds; toolbar ripple
  and system status changes were excluded from the comparison. Resume and Replay
  were activated and navigation continued to work.
- The slider at 50% visibly changed blur. Scrolling from the first items to item 7
  changed the list, gradient and rocket output.
- Returning from Home reactivated the existing process; Effects and its code
  dialog worked afterward. Exact physical progress preservation across that
  return was not measured; the lifecycle widget tests cover that behavior.
- The code dialog remained legible and supported horizontal code scrolling.
  Copy was tapped, but physical feedback was not captured; clipboard behavior is
  verified by the interaction tests.

The inspected process log contained **zero `E/flutter`, fatal or unhandled-error
entries** during these checks. The app was left on Overview.

A separate source-based accessibility check found strong contrast for the fixed
body/subtitle colors (15.53:1 and 9.40:1 respectively against #10151C), labeled
actions and unmodified Material mobile tap-target defaults. The repeated code
button label was improved to include each demo name, then analyzed on Flutter
3.41.4 and verified in the live desktop accessibility tree. That literal semantic
change does not alter the captured layout. Animated demonstration opacity/colors
were not assigned a constant contrast guarantee. No exhaustive screen-reader,
focus-order or per-control target-size audit is claimed.

No iOS runtime or executed Wasm app is claimed. A successful Wasm compiler dry
run is not Wasm runtime validation. The historical HTML renderer from #78 is
outside the supported Flutter range; modern browser results remain scoped to
the rows above.

### Example and documentation media

The media were recaptured after adding the Sliver animations link to Overview.
The new Overview PNG is 1100×900 and 109,859 bytes, and visibly includes the link.
All four GIFs were regenerated successfully and their final encoded frames were
visually checked. Layout and intentional loop behavior remain correct; dimensions,
frame counts and file sizes are unchanged from the preceding capture.

The final example contains **52 demonstrations**, searchable categories,
copyable code, five labeled navigation destinations, real pause/resume/replay,
reduced-motion previews and links to executable playback, visibility and sliver recipes.
Four PNG alternatives and four GIFs were recaptured from the real widgets,
fonts and shader assets with deterministic timestamps. GIF metadata was checked
with FFprobe; all are **600×780 at 20 fps**.

| Clip | Frames | Duration | Size in bytes |
| --- | --- | --- | --- |
| Overview | 72 | 3.6 seconds | 441,466 |
| Effects | 60 | 3 seconds | 291,378 |
| Visual | 280 | 14 seconds | 3,175,088 |
| Adapters | 60 | 3 seconds | 431,007 |

Overview and Visual capture complete playback cycles; the longer Visual clip
preserves both seven-second directions. Adapters drives the real slider through
a smooth round trip. A contact sheet of the first, quarter, middle, three-quarter and last frames
was visually checked: layout, icons and copy were legible. Visual completes its
round trip and the adapter slider returns smoothly. Overview and Effects
intentionally restart their entrance animation at the loop boundary; they are
not continuous loops without a reset. The palette is optimized after capture.
Static PNGs total 341,919 bytes and provide alternatives to animated media.
Regeneration commands
are in [the example guide](../example/README.md). Captures and widget tests complement the visual, keyboard-path and physical
checks above; they do not imply untested platform or accessibility coverage.

### Packaging and remaining scope

The [final publication dry run](validation/slivers-publish-2026-09-10.txt)
listed the sliver sources, library/recipe tests, executable recipe, sliver guide,
four GIFs and four PNGs and reported an approximately
**4 MB compressed archive**. It exited with code **65** and **one warning**:
50 checked-in files are modified in Git. No other package-validation issue was
reported. This is not a zero-warning result; no commit was created merely to
remove the warning, and nothing was published.

The file listing excluded local-only and generated build/preview artifacts.
Git tracking and ignore checks confirmed the local exclusions, and
`git diff --check` was clean. Earlier clean-export dry runs below describe older
snapshots and their smaller media files, not this archive. The current listing
contains the sliver addition and recaptured Overview media. Checks of the public
documentation found no local checkout paths, local IPs or private device-media
references.
The following scope limits remain independent of packaging.

- #30 now has implemented and behavior-tested Fade and Move effects; other
  sliver effects are outside this initial scope.
- JSON factories and a state machine (#60) were deferred to another delivery.
- A hosted public demo (#84) has not been deployed.
- #163 retains asynchronous startup for callback compatibility; #6 and #127
  have tested alternatives, not the originally requested API semantics.
- #64 factory attribution and selection are verified through the real Inspector
  service; graphical DevTools presentation was not visually inspected.
- #149 is mitigated, #165 is not reproduced on the tested SDK, and Safari remains
  unvalidated as described above.

No publication, deployment or external issue changes have been made.

## Previous baseline follow-up — 2026-09-10

The issue inventory was refreshed individually: 34 open upstream issues and
0 open fork issues. The working tree remains an unpublished release candidate.

- Flutter 3.47.2 / Dart 3.13.2: package analysis clean, **77 package tests
  passed**, example analysis clean, **6 example tests passed**.
- Flutter 3.41.4 / Dart 3.11.1: the same analysis and test results passed in an
  isolated copy, including the device rendering probe source. Package dry-run
  returned **0 warnings**, approximately 1 MB compressed; nothing was published.
- Flutter 3.47.2: release web build and debug Android ARM64 builds for both
  `lib/main.dart` and `tool/device_render_probe.dart` passed.
- New regression: toggle builders respond to inherited changes while filtering
  unchanged values and releasing their listener after unmount. Before the fix,
  the MediaQuery reproduction returned width 100 instead of 200; it passes after.
- Three additional tests characterize #163. A synchronous-start experiment
  removed the initial frame but moved callbacks before build and missed a
  time-zero effect callback. That experiment was reverted; the timing behavior
  is retained for compatibility.
- `autoreview --mode local`:
  **no accepted/actionable findings** in the final structured library review.
- Logs: [package tests](validation/package-3.47.2.txt),
  [example tests](validation/example-3.47.2.txt),
  [analysis](validation/analyze-3.47.2.txt),
  [review](validation/autoreview-2026-09-10.txt).

### Physical Android follow-up

Samsung SM-S711B, Android 16 / API 36, 1080×2340, Flutter 3.47.2 debug,
**Impeller / Vulkan** (confirmed by the app's runtime log).

- Installed and launched the example. Inspected all five tabs, replay,
  slider at approximately 50%, scrolling, rapid tab changes and returning from
  the home screen. The slider changed blur and the scrolled list changed motion.
- Installed the rendering probe. All four synchronized scale/filter variants,
  shimmer, blur and the fragment shader displayed. Pausing the comparison worked.
  Captured an eight-second comparison video and screenshots.
- Filtered each app process's log for Flutter errors, unhandled exceptions and
  fatal errors: none observed during these checks. Debug startup did report
  skipped frames, so this run does not establish release-mode performance.
- Restored the normal example after the probe. Local screenshots/video are in
  `build/device-validation/` (generated, excluded from publication). Build logs:
  [Android](validation/android-3.47.2.txt),
  [probe](validation/android-probe-3.47.2.txt),
  [web](validation/web-3.47.2.txt).

The first multi-ABI Android build generated a valid APK but its final copy
failed with `No space left on device` on the Mac. After removing this run's
temporary files, the ARM64 builds completed successfully. Flutter automatically
added `android.builtInKotlin=false` and `android.newDsl=false` to the example's
Gradle properties. The toolchain still warns about future removal of support for
Gradle 8.14, AGP 8.11.1 and Kotlin 2.2.20; those warnings did not fail the builds.

This is a native Android smoke test and a rendering comparison, not proof that
#149 is eliminated on every device. Preview #165 and browser reports in #78
remain unverified. No release APK, iOS runtime or frame-time benchmark was run.

The earlier validation below is preserved as a historical record and is not a
claim that this follow-up was rerun on Flutter 3.47.3.

## Previous validation — 2026-09-09

Validated on 2026-09-09. This is a local release candidate; it has not been
committed, pushed or published to pub.dev.

| Check | Flutter 3.41.4 / Dart 3.11.1 | Flutter 3.47.3 / Dart 3.13.3 |
| --- | --- | --- |
| Package analysis | Clean | Clean |
| Package tests | 73 passed | 73 passed |
| Example analysis | Clean | Clean |
| Example tests | 6 passed | 6 passed |
| Example release web build | Passed | Passed |
| Web compiler Wasm compatibility dry run | Passed | Passed |

The final strengthened disposal test was rerun with all 11 lifecycle tests on
3.47.3. The identical final 20-regression selection fails 15 cases on 5.0.0 and
passes all 20 on the updated fork, also on 3.47.3. See the
[issue audit and reproduction logs](issue-audit.md).

`flutter pub outdated` reports current direct dependencies. SDK-owned transitive
versions are intentionally left to Flutter. CI pins both validated Flutter
versions, rather than raising the package's minimum unnecessarily.

## Package and review

- `dart pub publish --dry-run`: **0 warnings**, approximately 1 MB compressed,
  using a clean exported working-tree copy with no `.git` directory. Running the
  same command inside the dirty Git checkout warns about uncommitted changes;
  that is expected until the release is committed.
- `git diff --check`: clean.
- `autoreview --mode local`:
  final Codex review reported **no accepted/actionable findings**. No findings
  were rejected or deferred to claim a clean review.
- Four PNGs and a 60-frame / 3-second GIF rendered from the actual example on
  Flutter 3.47.3. Inspected typography, icons, layout and captured animation
  frames; the capture tool and FFmpeg command are in the example guide.
- Browser smoke test of the release build: Overview, Adapters, Effects,
  slider at 50%, scrolling and Replay verified in the Codex in-app browser.
  Captured browser console errors: none.

## Explicit limits and device follow-up

No mobile device was connected and `simctl` listed no available iOS simulators.
Desktop/web validation does not prove hardware rendering on iOS/Android.

For device validation, run the example and check scaled text with and without
`filterQuality`, shimmer/blur/fragment shader rendering, scroll-driven motion,
rapid navigation/replay and return from background. Record device, OS, Flutter
version and renderer. Upstream #149, #165 and #78 remain limited/unverified as
explained in the audit; #163's general zero-event-loop-delay request remains open.
The 20 feature requests in the inventory are not reported as fixed bugs.

A Wasm compatibility dry run is a compiler check, not an executed Wasm app.
Native Android/iOS/macOS builds and store deployment were not validated here.
