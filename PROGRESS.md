# JS First Principles & DOM Lab — Project Progress

**Last Updated:** 2026-12-22 (Africa/Kigali)
**Current Phase:** Phase 3 — Learning system (Levels 1–9 written)

Status Legend:
- `Completed`: Implemented and verified on current environment.
- `Partial`: Implemented in Dart/Kotlin or unit-tested, pending live Android device/emulator verification or later phase completion.
- `Not Started`: Scheduled for a later phase.
- `Unsupported`: Blocked or unsupported by current host/platform capability (with details).

---

## Phase Breakdown (Section 51)

| Phase | Scope | Status | Notes |
| :--- | :--- | :--- | :--- |
| **Phase 1** | Inspection, architecture, dependencies, risks, sandbox-recovery & module-loading prototypes | **Completed on current host** | Flutter `3.50.3` / Dart `3.14.3`; current test suite, Android builds, and existing sandbox prototypes verified. |
| **Phase 2** | Foundation: structure, drawer, themes, settings basics, home, onboarding, local database | **Completed on current host and Pixel 3a** | Foundation screens, settings, and persistence pass host tests; prior debug/release device checks are recorded below. |
| **Phase 3** | Learning system: curriculum, lessons, exercises, progress (Level 1 first, then Levels 2–9) | **In progress** | Levels 1–6 are complete (30 lessons total). Levels 7–9 remain. Lesson search and "Then vs now" book comparisons were added. Device checks for Level 6 content are partial (see 2026-12-16). |
| **Phase 4** | JavaScript Lab: editor, sandbox, preview, console, errors | **Not Started** | — |
| **Phase 5** | Inspectors and visualizers (DOM tree, Event inspector, Execution/Scope/Prototype/Event Loop) | **Not Started** | — |
| **Phase 6** | Modules, Browser APIs and bundled libraries | **Not Started** | — |
| **Phase 7** | Remaining features: projects, adaptive learning, search, bookmarks, backup, notifications, rating, sharing, feedback, help, About | **Partial** | Quiz, Q&A, Programs, streaks, rating, sharing, updates, More apps, ads and Remove ads are done (2026-12-16). Bookmarks, backup, notifications and feedback remain. |
| **Phase 8** | Security, offline and compatibility hardening | **Not Started** | — |
| **Phase 9** | Testing and release (APK/AAB, compatibility matrix, offline release tests) | **Not Started** | — |

---

## Detailed Requirements Tracker

### Part 0 & Part VII — Project Setup & Android Configuration
- [x] Inspect directory, Flutter/Dart versions, Android config — **Completed** (`docs/ARCHITECTURE.md`)
- [x] Verify package compatibility & dependency audit — **Completed** (`pubspec.yaml`, `docs/ARCHITECTURE.md`)
- [x] Set `minSdk = 24`, `compileSdk = 36`, `targetSdk = 36`, AGP `9.3.1`, Kotlin `2.4.20` — **Completed** (`android/app/build.gradle.kts`)
- [x] Configure `AndroidManifest.xml` (`allowBackup="false"`, `network_security_config.xml`, documented `INTERNET`) — **Completed**
- [x] Build & install Android debug/release APK on available Android device — **Pass on Pixel 3a/API 32 for prior build; latest Module 1 debug build installed.** Minimum/modern Android matrix remains untested.

### Part I — Learning Experience & Curriculum (Sections 4–5)
- [x] First-Principles 7-stage lesson structure (Intro, Mental Model, Demo, Predict, Experiment, Explain, Assessment) — **Completed for Level 1** (prediction result remains gated until an answer is recorded)
- [x] Curriculum Levels 1–9 — **Partial** (Levels 1–6 are complete with 30 original verified lessons; Levels 7–9 are not yet authored)

### Part II — Interactive Laboratory (Sections 6–10)
- [ ] Code Lab & Playground UI (`re_editor` multi-file tabs, toolbar, mobile/desktop preview) — **Not Started** (Phase 4)
- [ ] DOM Tree Inspector & live property editing — **Not Started** (Phase 5)
- [ ] Event Inspector (capturing, target, bubbling) — **Not Started** (Phase 5)
- [ ] Console & beginner-friendly error explanations — **Partial** (`__jslab_runtime.js` captures `console.*`, `error`, `unhandledrejection`; the sandbox prototype displays logs; full lab console and explanations are Phase 4)
- [ ] Concept Visualizers — **Not Started** (Phase 5)

### Part III — Safe Execution & WebView Architecture (Sections 11–16)
- [x] 5-layer separation (Flutter app, editor, loopback server, isolated WebView, validated bridge) — **Completed**
- [x] Narrow validated bridge (`SandboxMessageValidator`, 64 KB cap, active `runId`) — **Completed**
- [x] Native WebView firewall (`shouldInterceptRequest`, `shouldOverrideUrlLoading`, disabled `file://` & downloads, CSP) — **Partial** (Pending live Android run)
- [x] External watchdog, Stop button, `WebViewRenderProcess.terminate()`, `onRenderProcessGone`, disposable `sandboxGeneration` recreation — **Partial** (Unit-tested with `FakeSandboxWebViewGateway`; pending live Android run)
- [x] API 24–28 loop-guard fallback (`JsLoopGuard`) — **Completed**
- [x] ES Modules via `LoopbackSandboxServer` (`127.0.0.1`) & `ModulePathResolver` — **Completed** (Pending live Android WebView run)
- [x] WebView capability & ES module detection — **Partial** (Pending live Android run)
- [ ] Browser vs Node.js comparison reference — **Not Started** (Phase 6)

### Part IV — Offline-First (Sections 17–21)
- [x] Zero mandatory internet calls in core architecture & dependencies — **Completed**
- [ ] Local bundled libraries (Lodash, Day.js, Chart.js, D3.js/SVG, Alpine.js) & offline mock Fetch lessons — **Not Started** (Phase 6)

### Part V — Data & Personal Learning (Sections 22–26)
- [x] SQLite schema, `v1 -> v2` migrations, `PRAGMA foreign_keys = ON`, repository interfaces, storage-full & corruption recovery, autosave lifecycle (`AutosaveCoordinator` + `AppLifecycleListener`), confirmation before delete — **Completed** (`lib/core/database/`, `lib/core/lifecycle/`)
- [x] Level 1 lesson progress, prediction completion, assessment attempts, mastery status, and completion activity saved through the existing repository — **Completed on host; live Android persistence unverified**
- [x] Lightweight preferences via `SharedPreferences` — **Completed** (`lib/features/settings/data/settings_repository.dart`)
- [x] Level 1 multiple choice, predict-output, find-error, behavioral-code, and concept self-check exercises with progressive hints, explanations, reference solutions, and saved attempts — **Implemented; sandbox behavioral execution awaits Android verification**
- [ ] Backup/export/import, adaptive learning, and built-in projects — **Not Started** (later curriculum and Phase 7 steps)

### Part VI — App Architecture & UX (Sections 27–36)
- [x] Centralized `AppTheme` (`LabSemanticColors`, Light/Dark/High-Contrast, >= 48dp touch targets, system bar styling, text scaling) — **Completed** (`lib/core/theme/app_theme.dart`, `lib/app.dart`)
- [x] Material 3 Navigation Drawer shell with expandable categories, header progress, state preservation (`IndexedStack`), toolbar theme cycle, predictable `PopScope` back navigation — **Completed** (`lib/features/navigation/presentation/app_shell_screen.dart`)
- [x] Home Dashboard (welcome, Level 1 starting path / continue learning, progress & mastery, quick access, offline Daily Challenge, recommendations, recent activity) — **Completed** (`lib/features/home/`)
- [x] Onboarding (4-step offline intro, Predict Before Run, theme preview, Skip, Replay, completion saved) — **Completed** (`lib/features/onboarding/`)
- [x] Settings (Appearance, Learning, Editor, Sandbox synced to watchdog, Storage & Data stats + reset confirmations, Application info) — **Completed** (`lib/features/settings/`)
- [x] Offline About & Privacy Policy + Open-Source Licenses — **Completed** (`lib/features/settings/presentation/about_privacy_screen.dart`)
- [ ] Search, Bookmarks, Notifications, Rating, Share, Feedback, Help — **Partial** (offline lesson search on the Curriculum screen is implemented; the rest is Phase 7)

### Part VIII & IX — Testing, Release & Documentation (Sections 41–52)
- [x] Host verification (2026-12-12): `flutter pub get` passed; latest `flutter analyze` passed with no issues; latest `flutter test` passed (`30/30`); all nine Level 1 demo snippets executed without JavaScript errors in Node.js `22.22.1`.
- [x] Android build verification: JDK 17 selected explicitly; SDK Command-line Tools, NDK `28.2.13676358`, platforms 35/36, and CMake 3.22.1 are installed. The updated Module 1 debug APK built and ran on the Pixel. Module-specific interaction checks are still in progress.
- [x] Requirements source located at `../js-dom-lab-final-prompt.md` and followed for this Level 1 step.
- [ ] Android compatibility, offline release APK & recovery tests on min/max devices — **Not Started** (Deferred until Android SDK/device testing)

## Ubuntu + Pixel 3a verification round (2026-12-12)

Device: **Google Pixel 3a**, Android **12 / API 32**, Android WebView **158.0.8127.94** (`com.google.android.webview`), serial **92TAY04B4U**.

| Check | Result | Evidence / next action |
| :--- | :--- | :--- |
| `flutter doctor -v` | **Partial** | Android SDK tools and Pixel are detected; doctor also reports missing optional Chrome/Linux desktop toolchains and a GitHub network probe failure. |
| Java/JDK | **Partial** | OpenJDK 17 JDK is installed and has `javac`; PATH selects Java 25, whose toolchain directory lacks `javac`. Builds use `JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64`. Project targets Java 17. |
| `flutter devices` | **Pass** | Pixel 3a detected as `92TAY04B4U`, Android 12 API 32. |
| `adb devices -l` | **Pass** | Pixel listed as `device` over USB. An initial sandboxed ADB start failed; the authorized unsandboxed query succeeded. |
| Developer attribution | **Pass** | Central value `AppMetadata.developerName` is displayed on About and named in README. |
| `flutter analyze` | **Pass** | Latest run: no issues found. |
| `flutter test` | **Pass** | Latest run after prediction persistence fix: all 30 tests passed. |
| Debug APK build | **Pass** | Latest `flutter build apk --debug` completed. The updated debug APK was installed/launched on Pixel 3a over the existing app, preserving local data. |
| Release APK build | **Pass** | Latest `flutter build apk --release` completed; APK is 54.5 MB. Installed over the existing debug APK and launched on Pixel 3a without clearing app data. |
| Install and launch on Pixel | **Pass** | Debug app launched; user confirmed open. Logs show WebView `158.0.8127.94` initialized. Runtime preview and behavioral tests were exercised directly with ADB. Startup emitted skipped-frame warnings. |
| Navigation drawer | **Pass** | User confirmed the drawer opened. |
| Curriculum list | **Pass** | User confirmed the Level 1 lesson list appeared. |
| Lesson screen runtime | **Pass after fixes** | Live logs found two PageStorage type collisions: a code scroller tried to read a boolean as a scroll offset, and assessment ExpansionTiles tried to read a double as expanded state. Added unique PageStorage keys to code scrollers, demo output, model answer, and reference solution. Latest analyze and all 30 tests pass; user and direct UI inspection confirmed the lesson and solution panel render normally. |
| Prediction gate and feedback | **Pass** | User confirmed the result stayed hidden and **Check prediction** was disabled before selection; after choosing an answer and tapping the button, the result and feedback appeared. |
| Saved prediction selection | **Pass after fix** | The first offline cold restart revealed feedback was restored without the selected answer. Prediction checks now save the selected option in the existing assessment-attempt table and reload it on lesson open. Regression test asserts the saved option/correctness; on Pixel, the selected option and “Correct prediction” feedback both returned after a cold restart in Airplane Mode. |
| Experiment stage navigation | **Pass** | User confirmed **Continue** opened the Experiment stage. |
| Lesson experiment in sandbox | **Pass** | User confirmed the app message: “Example sent to the sandbox. Open Sandbox Prototype to see the preview and console,” then confirmed the example appeared in the preview. |
| Sandbox offline warning | **Pass after fix** | UI hierarchy showed WebView's auto-request for root `/favicon.ico` was logged as blocked. Added an inline `data:,` favicon to generated HTML. After hot restart, ES Modules + DOM ran with only the expected `[LOG] ES modules loaded! Initial count: 0`; favicon warning no longer appeared. |
| Infinite-loop stop/recovery | **Pass** | On Pixel 3a, selected `while (true) {}`, tapped Run then Stop / Recover. UI reported watchdog detection at 4003 ms, `Fresh sandbox WebView recreated (#2). Ready for next run.` A subsequent ES Modules run completed cleanly with the preview usable. |
| Assessment hints | **Pass** | Direct UI inspection confirmed the first hint text appeared after tapping **Show hint 1 of 2**. |
| Saved assessment attempts | **Pass** | Correct multiple-choice submission increased pass count to 1 of 3. After leaving and reopening the lesson, the UI showed `Earlier saved attempts: 2`; a later code completion attempt also persisted. |
| Reference solution | **Pass after fix** | An incorrect starter-code submission ran both behavioral checks (`Got: undefined`), and **Show one possible solution** expanded to show the expected `greet` function. This verified device behavioral execution and the repaired expansion key. |
| Self-check model answer | **Pass** | Tapping **Show model answer** changed the label to **Model answer shown** and displayed the expected core-JS/browser-DOM explanation on the Pixel. |
| All nine Level 1 lessons | **Pass** | Opened and verified the lesson title/Introduction screen for all nine Level 1 cards on Pixel 3a: What JavaScript Is; Statements, Expressions & Errors; var/let/const; Primitive vs Reference Values; Operators/Comparisons/Coercion; Conditionals & Loops; Functions/Parameters/Return Values; Arrays/Objects/Array Methods; Destructuring/Spread/Templates/Errors. |
| Mastery progress | **Pass** | Pixel UI showed saved progress for lesson 1 (60% on Curriculum list; 40% in the reopened lesson header after further attempts), and other opened lessons moved from Not started to In progress at 15%. |
| Nine Level 1 lessons | **Pass** | Opened all nine lesson intro screens on Pixel 3a. |
| Sandbox experiment, loop stop/recovery, hints, solutions, saved attempts | **Pass** | See detailed checks above. |
| Airplane Mode debug restart | **Pass** | Debug app cold-restarted with Airplane Mode enabled. Dashboard and lesson opened offline; selected prediction and feedback persisted after restart. Earlier offline sandbox preset execution was clean. |
| Release APK device checks | **Pass (core offline checks)** | Release app installed/launched over existing data while offline; dashboard, saved first-lesson prediction, ES Modules + DOM preview/console, infinite-loop watchdog recovery, and a clean DOM rerun after recovery were verified. Release lesson-to-sandbox handoff was not rechecked in this release pass. |
| Airplane Mode restored | **Pass** | Airplane Mode was disabled after the offline checks; device reports `disabled`. |

**Setup completed by user:** OpenJDK 17, Android SDK Command-line Tools 13.0, accepted Android licenses, Android Platforms 35/36, build-tools 36.0.0, NDK `28.2.13676358`, and CMake 3.22.1 are installed. The Pixel 3a (`92TAY04B4U`) is connected and running the debug build for live checks.

## Level 1 — Module 1 content enrichment (2026-12-12)

Scope: `What JavaScript Is & Where It Runs` and `Statements, Expressions & Errors`. This completes only Module 1; Module 2 and later curriculum steps have not been started.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Lesson content and interactive additions | **Implemented** | Added original analogies, four-step diagrams, line notes, two extra worked examples per lesson, expected outputs, concept-colored callouts, token definitions, and syntax highlighting. Content versions advanced from 1 to 2 while retaining lesson IDs. |
| `flutter analyze` | **Pass** | Latest run: no issues found. |
| `flutter test` | **Pass** | Latest run: all 30 tests passed. The lesson-flow widget regression covers the analogy, four-step diagram, worked-example expansion, and prediction gate; it scrolls off-screen content into view before tapping. |
| Module 1 JavaScript examples | **Pass** | Executed the demonstration, added examples, parse-error prediction, runtime-error distinction, and ASI examples using Node.js. Outputs matched the lesson explanations. |
| Debug APK | **Pass** | `flutter build apk --debug` completed; `flutter run -d 92TAY04B4U` installed and launched it over the existing app without clearing data. After the contrast and handoff fixes, the debug APK was rebuilt and installed with `adb install -r`, preserving data. |
| Pixel 3a introduction / analogy | **Pass** | Learner confirmed the first enriched lesson opened and the blue Concept Analogy card appeared. |
| Pixel 3a tappable code definition | **Pass** | Learner tapped the underlined `typeof`; its popup correctly identifies it as an operator. |
| Pixel 3a worked-example expansion | **Pass** | Learner expanded “Core JavaScript works in either host” and confirmed it showed the code and expected output `5`. |
| Pixel 3a diagram steps | **Pass** | Learner advanced from “STEP 1 OF 4” to “STEP 2 OF 4”; the progress indicator moved with the step. |
| Pixel 3a second lesson introduction | **Pass** | Learner confirmed `Statements, Expressions & Errors` opens and displays its analogy and warning cards. |
| Pixel 3a second lesson worked-example output | **Pass** | After verifying the top title was `Statements, Expressions & Errors`, learner confirmed “An expression produces a value” shows `18`. The earlier `5` was on the first lesson, where it is correct. |
| Pixel 3a second lesson prediction gate | **Pass** | Learner confirmed the result stays hidden and **Check prediction** is disabled before selecting an option. |
| Pixel 3a second lesson prediction feedback | **Pass** | Learner selected the correct option and confirmed the feedback explains that parsing fails before line 1 executes. |
| Pixel 3a lesson experiment handoff | **Pass** | For `Statements, Expressions & Errors`, learner tapped **Run example in sandbox** and confirmed the app reported that the example was sent. |
| Pixel 3a lesson sandbox preview / console | **Pass with warning to investigate** | Directly opened the exact second lesson and ran it again. Preview showed `Check console output.`; console showed `makeUser() returned: undefined`. No offline-policy block appeared. A stale bridge message warning (`runId does not match the active sandbox run`) appeared once. |
| Release APK with Module 1 update | **Not Tested** | Release verification was done for the previous build. Rebuild/retest only if needed for this module's release check. |
| Dark-theme semantic contrast after fix | **Not Tested on rebuilt APK** | Central success/warning foreground colors were changed for readable contrast; APK rebuilt and installed, but the post-install color card still needs a visual check. |
| Airplane Mode on latest Module 1 APK | **Not Tested** | Airplane Mode was off after install (`settings get global airplane_mode_on` returned `0`). Earlier baseline offline checks are documented above. |
| Android crash/WebView logs | **No Module 1 app crash found** | No Flutter fatal exception found. One unrelated WebView renderer (`dywx.larkplayer`) was killed by system memory pressure; a separate stale bridge runId warning appeared in the sandbox console. |

## Level 1 — Module 2 content enrichment (2026-12-12)

Scope: `var`, `let`, and `const`; primitive types; BigInt and Symbol; null/undefined; primitive copying versus shared object references. Existing lesson IDs are unchanged; both content versions advanced from 1 to 2.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Both lessons now include original analogies, four-step diagrams, tappable token definitions, line-annotated demonstrations, two additional worked examples with expected output and line notes, prediction gates, quizzes/exercises, hints, and solutions. |
| Module 2 JavaScript examples | **Pass** | Node.js 22.22.1 checked 12 snippets: both demos, four worked examples, two prediction snippets, two experiment starters, and both behavioral reference solutions. Outputs matched the lesson text. |
| `flutter analyze` | **Pass** | Latest run after Module 2: no issues found. |
| `flutter test` | **Pass** | Latest run after Module 2: all 31 tests passed. Added a curriculum regression for Module 2 enrichment fields. |
| Pixel 3a / Android checks | **Not Tested** | Per current instruction, wait until all curriculum modules are built before testing new lesson content on the phone. |
| Debug/release APK with Module 2 | **Not Tested** | The earlier debug APK predates Module 2. APK builds and phone checks are deferred until the curriculum is complete. |

**Historical next step (completed):** enrich Level 1 Module 3 (`Operators, Decisions & Functions`) in the existing `module3_logic_and_problem_solving.dart` lesson data. The next exact step is recorded with its completed verification below.

## Level 1 — Module 3 content enrichment (2026-12-12)

Scope: operators, comparisons, coercion and truthiness; conditionals and loops; functions, parameters, default values, and return behavior. Existing lesson IDs were preserved and all three content versions advanced from 1 to 2.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Three lessons now include original analogies, four-step diagrams, tappable word labels, line-annotated demonstrations, two extra worked examples each, expected outputs, prediction prompts, experiments, quizzes, hints, and solutions. |
| Module 3 JavaScript examples | **Pass** | Node.js 22.22.1 checked all 19 demonstration, worked, prediction, experiment, exercise, and reference-solution snippets. Outputs matched the lesson text. |
| `flutter analyze` | **Pass** | Latest run after Module 3: no issues found. |
| `flutter test` | **Pass** | Latest run after Module 3: all 32 tests passed. Added a curriculum regression for Module 3 enrichment fields. |
| Pixel 3a / Android checks | **Not Tested** | New lesson content will be tested on the phone only after all curriculum modules are authored. |
| Debug/release APK with Module 3 | **Not Tested** | APK builds and phone checks are deferred until the full curriculum is complete. |

## Level 1 — Module 4 content enrichment (2026-12-12)

Scope: arrays of records and object properties; choosing `map`, `filter`, `reduce`, `find`, `some`, `every`, and `forEach`; understanding returned collections and avoiding unintended mutation. The existing lesson ID is unchanged and its content version advanced to 2.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an original analogy, 11 tappable word labels, a four-step visual model, line-by-line demo notes, two worked examples with per-line notes, prediction, experiment Try items, quiz, two exercises with hints, and a reference solution. |
| Module 4 JavaScript examples | **Pass** | Node.js 22.22.1 ran all 6 code snippets (demo, 2 worked examples, prediction, experiment, reference solution); outputs matched expected text. Both behavioral cases passed. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 33 tests passed. Added regression assertions for Module 4 enrichment. |
| Pixel 3a / Android checks | **Not Tested** | New lesson content will be tested on the phone only after all curriculum modules are authored. |
| Debug/release APK with Module 4 | **Not Tested** | APK builds and phone checks are deferred until the full curriculum is complete. |

## Level 1 — Module 5 content enrichment (2026-12-12)

Scope: array/object destructuring, spread versus rest, default values, template literals, shallow copies, and `try`/`catch`/`finally`. The existing lesson ID is unchanged and its content version advanced to 2.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an original analogy, 11 tappable word labels, a four-step visual model, 13 line-by-line demo notes, two worked examples with line notes, prediction, experiment Try items, find-the-error and code-completion exercises, hints, and a reference solution. |
| Module 5 JavaScript examples | **Pass** | Node.js 22.22.1 ran all 5 snippets (demo, 2 worked examples, prediction, experiment); outputs matched expected text. Both JSON behavioral cases and the shallow-copy behavior check passed. |
| `flutter analyze` | **Pass** | No issues found after correcting escaped JavaScript template interpolations. |
| `flutter test` | **Pass** | All 34 tests passed. Added regression assertions for Module 5 enrichment. |
| Pixel 3a / Android checks | **Not Tested** | New lesson content will be tested on the phone only after all curriculum modules are authored. |
| Debug/release APK with Module 5 | **Not Tested** | APK builds and phone checks are deferred until the full curriculum is complete. |

**Historical next step (completed):** inspect the curriculum model and add Level 2 Module 1 (`Source Processing & Call Stack`) with catalog and screen grouping support. Verification and the next active step are recorded below.

## Level 2 — Module 1 content and catalog support (2026-12-12)

Scope: source execution, execution contexts, function parameters, stack frames, synchronous calls, return values, nested calls and stack-trace reasoning. Added the first Level 2 module with one complete original lesson. The catalog now exposes modules by level, and the curriculum screen groups available modules under their level headings while preserving Level 1 IDs and lesson progress.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Lesson includes an analogy, seven tappable code labels, a four-step call-stack diagram, six line-by-line demo notes, two worked examples with line notes, Predict Before Run, sandbox Try items, quiz, code exercise, hints and reference solution. |
| Level 2 JavaScript examples | **Pass** | Node.js 22.22.1 ran all 5 snippets (demo, 2 worked examples, prediction, experiment); outputs matched expected order and values. Both behavioral cases passed. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 35 tests passed, including Level 1 catalog compatibility, Level 2 lesson metadata, and curriculum navigation. |
| Pixel 3a / Android checks | **Not Tested** | All new curriculum content remains queued for device testing after authoring is complete. |
| Debug/release APK with Level 2 Module 1 | **Not Tested** | APK builds and phone checks are deferred until the full curriculum is authored. |

**Historical next step (completed):** author Level 2 Module 2 (`Bindings, Scope & Hoisting`) with original scope and hoisting material. Its implementation and checks are recorded below.

## Level 2 — Module 2 content (2026-12-12)

Scope: lexical scope and outward lookup; function versus block scope; shadowing; `var` initialization; function declarations; `let`/`const` temporal dead zone; and safe interpretation of hoisting. Added one complete original lesson using the new Level 2 catalog flow.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an original analogy, seven tappable word labels, four-step scope diagram, 14 line-by-line demo notes, two worked examples with complete line notes, prediction, sandbox Try items, quiz, code exercise, hints and solution. |
| Level 2 JavaScript examples | **Pass** | Node.js 22.22.1 ran all 5 snippets (demo, 2 worked examples, prediction, experiment); output and ReferenceError behavior matched expectations. The lexical-scope exercise passed. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 36 tests passed, including the new Module 2 lesson regression test. |
| Pixel 3a / Android checks | **Not Tested** | Device checks wait until all curriculum modules are authored. |
| Debug/release APK with Level 2 Module 2 | **Not Tested** | APK builds and phone checks are deferred until the full curriculum is authored. |

**Historical next step (completed):** author Level 2 Module 3 (`Functions, Callbacks & Closures`) with original callback and closure examples. Its implementation and verification appear below.

## Level 2 — Module 3 content (2026-12-12)

Scope: first-class and higher-order functions, callbacks, lexical capture, closure lifetime, independent state, and the distinction between copying an object reference and reassigning a parameter. Added one complete original lesson.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an original analogy, eight tappable word labels, a four-step closure diagram, ten line-by-line demo notes, two worked examples with line notes, prediction, sandbox Try items, quiz, code exercise, progressive hints and solution. |
| Level 2 JavaScript examples | **Pass** | Node.js 22.22.1 ran all 5 snippets (demo, 2 worked examples, prediction, experiment); outputs matched. Both closure-state behavioral cases passed. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 37 tests passed, including the Module 3 curriculum regression test. |
| Pixel 3a / Android checks | **Not Tested** | Device checks wait until all curriculum modules are authored. |
| Debug/release APK with Level 2 Module 3 | **Not Tested** | APK builds and phone checks are deferred until the full curriculum is authored. |

**Historical next step (completed):** author Level 2 Module 4 (`this` and Function Invocation), covering call-site receivers and explicit invocation forms. Its implementation and verification are recorded below.

## Level 2 — Module 4 content (2026-12-12)

Scope: method and detached calls, strict-mode plain calls, call/apply/bind, constructor calls with `new`, and lexical `this` in arrows. Added one complete original lesson.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an original analogy, eight tappable word labels, four-step receiver diagram, eight line-by-line demo notes, three worked examples with annotations, prediction, sandbox Try items, quiz, code exercise, hints and reference solution. |
| Level 2 JavaScript examples | **Pass** | Node.js 22.22.1 ran all 6 snippets (demo, 3 worked examples, prediction, experiment); outputs matched. Bound-receiver behavioral case passed. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 38 tests passed, including the Module 4 regression test. |
| Pixel 3a / Android checks | **Not Tested** | Device checks wait until all curriculum modules are authored. |
| Debug/release APK with Level 2 Module 4 | **Not Tested** | APK builds and phone checks are deferred until the full curriculum is authored. |

**Historical next step (completed):** author Level 2 Module 5 (`Prototypes, Classes & Memory`) with original property-lookup and reference examples. Its implementation and verification are recorded below.

## Level 2 — Module 5 content (2026-12-12)

Scope: own and inherited properties, prototype-chain lookup, `Object.create`, class methods, constructors, shallow copying, shared nested values, and reachability-based garbage collection. Added one complete original lesson.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an original analogy, nine tappable word labels, four-step object/memory diagram, nine line-by-line demo notes, two worked examples with annotations, prediction, sandbox Try items, quiz, code exercise, progressive hints and solution. |
| Level 2 JavaScript examples | **Pass** | Node.js 22.22.1 ran all 5 snippets (demo, 2 worked examples, prediction, experiment); output matched. Prototype lookup behavioral case passed. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 39 tests passed, including the Module 5 curriculum regression test. |
| Pixel 3a / Android checks | **Not Tested** | Device checks wait until all curriculum modules are authored. |
| Debug/release APK with Level 2 Module 5 | **Not Tested** | APK builds and phone checks are deferred until the full curriculum is authored. |

**Historical next step (completed):** author Level 3 Module 1 (`Event Loop & Scheduling`) and verify its callback order in a browser-capable runtime. The lesson and check results are recorded below.

## Level 3 — Module 1 content (2026-12-12)

Scope: synchronous execution, call stack completion, browser tasks, promise and `queueMicrotask` microtasks, microtask checkpoints, and optional rendering opportunities. The lesson distinguishes the useful beginner diagram from the HTML Standard's multiple task-source scheduling model.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an original analogy, eight tappable word labels, a four-step scheduler diagram, five line-by-line demo notes, two worked examples with line notes, prediction, interactive DOM Try experiment, quiz, synchronous code exercise, hints and solution. |
| Event-loop JavaScript examples | **Pass in browser** | Firefox 162 headless ran all 6 snippets: demo, both worked examples, prediction, DOM experiment, and exercise solution. Outputs matched. The DOM experiment finished with `Timer task ran`. |
| Browser output order | **Pass** | Firefox observed `script start`, `script end`, promise microtask, queued microtask, nested microtask, timer task. The ordering matches MDN and WHATWG guidance. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 40 tests passed, including Level 3 catalog and lesson coverage assertions. |
| Book figure review | **Resolved** | The figure is PDF page 52 (printed page 36), not printed page 52. Full-page rendering makes the labels readable: Figure 3-2 shows `prompt`; Figure 3-3 shows `alert`. It does not add a unique event-loop concept; its modernized browser-dialog context is mapped to Level 6 Module 4. |
| Pixel 3a / Android checks | **Not Tested** | New curriculum content remains queued for device testing after all modules are authored. |
| Debug/release APK with Level 3 Module 1 | **Not Tested** | APK builds and device checks are deferred until the complete curriculum is authored. |

**Historical next step (completed):** author Level 3 Module 2 (`Timers & Callbacks`) and verify its timer behavior in Firefox. The lesson and check results are recorded below.

## Level 3 — Module 2 content (2026-12-12)

Scope: `setTimeout`, `setInterval`, callback invocation, minimum delay versus actual scheduling, interval repetition, cancellation, and monotonic time for elapsed-time measurement. Added one complete original lesson with a real button-driven browser experiment.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an original analogy, eight tappable word labels, a four-step timer model, nine line-by-line demo notes, two worked examples with line notes, prediction, clickable DOM Try experiment, quiz, scheduler code exercise, hints and solution. |
| Timer examples | **Pass in browser** | Firefox 162 headless ran all 6 snippets: interval demo, two worked examples, prediction, button-triggered DOM experiment, and behavioral exercise. Expected outputs matched; the interval stopped at tick 3. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 41 tests passed, including the Module 2 regression. |
| Pixel 3a / Android checks | **Not Tested** | Device checks wait until all curriculum modules are authored. |
| Debug/release APK with Level 3 Module 2 | **Not Tested** | APK builds and device checks are deferred until the complete curriculum is authored. |

**Historical next step (completed):** author Level 3 Module 3 (`Promises`) with original chain, recovery, combinator, and browser examples. Verification is recorded below.

## Level 3 — Module 3 content (2026-12-12)

Scope: pending/fulfilled/rejected states; then/catch/finally behavior; chaining, propagation and recovery; and the distinct settlement rules of `Promise.all`, `race`, `allSettled`, and `any`. The lesson uses locally fulfilled/rejected promises and no network dependency.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an analogy, ten tappable word labels, four-step promise-state diagram, nine line-by-line demo notes, three annotated worked examples, prediction, clickable offline DOM experiment, quiz, concept explanation exercise, hints and model answer. |
| Promise examples | **Pass in browser** | Firefox 162 headless ran all 6 snippets: demo, three worked examples, prediction, and button-driven DOM experiment. All/fail-fast/race/allSettled/any output and recovery order matched. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 42 tests passed, including Module 3 coverage assertions. |
| Pixel 3a / Android checks | **Not Tested** | Device checks wait until all curriculum modules are authored. |
| Debug/release APK with Level 3 Module 3 | **Not Tested** | APK builds and device checks are deferred until the full curriculum is authored. |

**Historical next step (completed):** author Level 3 Module 4 (`async`/`await` and Data Loading) using local mock responses and verify its success/error states in Firefox. The lesson and verification are recorded below.

## Level 3 — Module 4 content (2026-12-13)

Scope: async function return values, await suspension and resumption, JSON body parsing, HTTP status handling, network rejection, loading/success/error states, and offline mock data. The lesson does not rely on an external server.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an analogy, nine tappable word labels, four-step data-flow diagram, 14 per-line demo notes, two annotated worked examples, prediction, clickable offline DOM experiment, quiz, HTTP/Fetch self-check, hints, model answers, and error-state variation. |
| Async/browser examples | **Pass in browser** | Firefox 162 ran all 5 lesson code snippets. Also checked a rejected mock variation. Promise order, success text, HTTP fallback, rejection fallback, and Promise.all ordering matched. No live network request was made. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 43 tests passed after correcting the expected line-note count from 15 to 14; the actual code has 14 lines and each line is annotated. |
| Pixel 3a / Android checks | **Not Tested** | Device checks remain deferred until every module is authored. |
| Debug/release APK with Level 3 Module 4 | **Not Tested** | APK builds and device checks are deferred until the complete curriculum is authored. |

**Historical next step (completed):** author Level 3 Module 5 (`Races, Cancellation & Recovery`) and verify its request-race and cancellation flows in Firefox. The lesson and checks are recorded below.

## Level 3 — Module 5 content (2026-12-13)

Scope: stale-result races, request versions, Promise.race limits, AbortController/AbortSignal, cooperative cancellation, expected AbortError recovery, and guarded UI cleanup. Browser tests use local timer work and make no network request.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an analogy, nine tappable word labels, four-step freshness diagram, nine line-by-line demo notes, two worked examples with annotations, prediction, clickable search/cancel experiment, quiz, code exercise, hints and solution. |
| Race/cancellation examples | **Pass in browser** | Firefox 162 ran all 6 snippets and both DOM flows. Only the newest simulated result displayed; Promise.race's losing timer still ran; AbortSignal produced AbortError; manual cancellation showed Canceled. |
| `flutter analyze` | **Pass** | No issues found after escaping the JavaScript template literal in Dart source. |
| `flutter test` | **Pass** | All 44 tests passed, including Module 5 enrichment checks. |
| Pixel 3a / Android checks | **Not Tested** | Device checks remain deferred until all curriculum modules are authored. |
| Debug/release APK with Level 3 Module 5 | **Not Tested** | APK builds and device checks are deferred until the complete curriculum is authored. |

**Historical next step (completed):** author Level 4 Module 1 (`From Markup to a DOM Tree`) and verify the parsing and DOM examples in Firefox. The lesson and checks are recorded below.

## Level 4 — Module 1 content (2026-12-13)

Scope: semantic markup; browser parsing; Document, element, attribute, and text nodes; parent/child relationships; `children` versus `childNodes`; creating elements; and safe text insertion. Examples use the browser DOM.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an analogy, ten tappable word labels, a four-step DOM tree diagram, six line-by-line demo notes, two worked examples with line notes, prediction, clickable element-creation experiment, quiz, behavioral DOM exercise, hints and solution. |
| DOM examples | **Pass in browser** | Firefox 162 ran all 6 snippets: demo, two worked examples, prediction, interactive DOM experiment, and behavioral solution. Parsing, node counts, button update, and safe literal text matched. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 45 tests passed, including Level 4 catalog and enrichment assertions. |
| Pixel 3a / Android checks | **Not Tested** | Device checks remain deferred until all curriculum modules are authored. |
| Debug/release APK with Level 4 Module 1 | **Not Tested** | APK builds and device checks are deferred until the complete curriculum is authored. |

**Historical next step (completed):** author Level 4 Module 2 (`Finding and Traversing Nodes`) and verify selectors and collection behavior in Firefox. The lesson and checks are recorded below.

## Level 4 — Module 2 content (2026-12-13)

Scope: `document`/`window`, CSS selectors, single and multiple results, null guards, `closest`, parent/child/sibling traversal, and static NodeLists versus live HTMLCollections. Browser-only examples exercise actual DOM APIs.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an analogy, ten tappable word labels, four-step traversal diagram, 12 line-by-line demo notes, two annotated worked examples, prediction, clickable event-delegation experiment, quiz, selector code exercise, hints and solution. |
| DOM examples | **Pass in browser** | Firefox 162 ran all 6 snippets. Selectors, traversal, collection lengths, button delegation, and null-safe result checks matched. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 46 tests passed, including Level 4 Module 2 metadata assertions. |
| Pixel 3a / Android checks | **Not Tested** | Device checks remain deferred until all curriculum modules are authored. |
| Debug/release APK with Level 4 Module 2 | **Not Tested** | APK builds and device checks are deferred until the complete curriculum is authored. |

**Historical next step (completed):** author Level 4 Module 3 (`Creating and Updating the Page`) and verify safe DOM updates in Firefox.

## Level 4 — Module 3 content (2026-12-13)

Scope: create, configure, append, replace, and remove nodes; attributes and `dataset`; `classList` and inline style; and literal text versus parsed markup. The lesson emphasizes safe handling of user-provided text.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an analogy, ten tappable word labels, four-step mutation diagram, nine line-by-line demo notes, two annotated worked examples, prediction, clickable add/toggle DOM experiment, quiz, behavioral DOM exercise, hints and solution. |
| DOM examples | **Pass in browser** | Firefox headless ran all 6 snippets: demo, two worked examples, prediction, button experiment (two clicks), and behavioral solution. Outputs matched; the status item remained literal text while its class and `data-state` changed. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 47 tests passed, including Level 4 Module 3 metadata assertions. |
| Pixel 3a / Android checks | **Not Tested** | Device checks remain deferred until all curriculum modules are authored. |
| Debug/release APK with Level 4 Module 3 | **Not Tested** | APK builds and device checks are deferred until the complete curriculum is authored. |

**Historical next step (completed):** author Level 4 Module 4 (`Forms, Rendering & Safe Updates`) with accessible form input, validation, and safe DOM updates.

## Level 4 — Module 4 content (2026-12-13)

Scope: labels and named controls, constraint validation, submit events, `FormData`, safe status updates, `DocumentFragment`, and the browser’s separate rendering schedule. Client-side checks are described as usability support rather than a security boundary.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an analogy, twelve tappable word labels, a four-step input-to-response model, eight line-by-line demo notes, two annotated examples, prediction, interactive accessible form, quiz, safe DOM code exercise, hints and solution. |
| Form and DOM examples | **Pass in browser** | Firefox headless ran the demo, both worked examples, prediction, behavioral solution, and interactive form. FormData included named fields, the fragment moved three children, missing names returned null, invalid required input blocked submit, and a valid tag-like name appeared as literal text. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 48 tests passed, including Level 4 Module 4 metadata assertions. |
| Pixel 3a / Android checks | **Not Tested** | Device checks remain deferred until all curriculum modules are authored. |
| Debug/release APK with Level 4 Module 4 | **Not Tested** | APK builds and device checks are deferred until the complete curriculum is authored. |

**Historical next step (completed):** author Level 5 Module 1 (`Event Basics`) and verify event listener behavior in Firefox.

## Level 5 — Module 1 content (2026-12-13)

Scope: `addEventListener`, click targets, event fields, cancelable defaults, keyboard events, the `once` option, live `input` updates, submit/reset event concepts, and listener lifecycle. The interactive control uses a native button for keyboard support.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an analogy, thirteen tappable word labels, four-step listener model, seven line-by-line demo notes, two annotated examples, bubbling prediction, interactive live input/clear experiment, quiz, callback exercise, hints and solution. |
| Event examples | **Pass in browser** | Firefox headless ran all 6 flows: nested click target/currentTarget, canceled default action, one-time keyboard listener, target/bubble prediction, callback exercise, and input/clear experiment. All output and state matched. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 49 tests passed, including Level 5 Module 1 metadata assertions. |
| Pixel 3a / Android checks | **Not Tested** | Device checks remain deferred until all curriculum modules are authored. |
| Debug/release APK with Level 5 Module 1 | **Not Tested** | APK builds and device checks are deferred until the complete curriculum is authored. |

**Historical next step (completed):** author Level 5 Module 2 (`Event Flow`) and verify propagation order and event-control differences in Firefox.

## Level 5 — Module 2 content (2026-12-13)

Scope: capture, target, bubbling, propagation paths, capture listener options, `stopPropagation`, `preventDefault`, and how event cancellation differs from stopping propagation.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an analogy, twelve tappable word labels, a four-step event-path diagram, six line-by-line demo notes, two annotated examples, capture/stop prediction, interactive nested-button flow, quiz, capture-listener exercise, hints and solution. |
| Event examples | **Pass in browser** | Firefox headless ran all 6 flows: capture/target/bubble order, stopped propagation, canceled default with continued bubbling, prediction, capture exercise, and both checkbox states in the interactive example. Output matched. |
| `flutter analyze` | **Pass** | No issues found. |
| `flutter test` | **Pass** | All 50 tests passed, including Level 5 Module 2 metadata assertions. |
| Pixel 3a / Android checks | **Not Tested** | Device checks remain deferred until all curriculum modules are authored. |
| Debug/release APK with Level 5 Module 2 | **Not Tested** | APK builds and device checks are deferred until the complete curriculum is authored. |

**Historical next step (completed):** author Level 5 Module 3 (`Delegation & Custom Events`) and verify dynamic child handling and custom event detail in Firefox.

## Level 5 — Module 3 content (2026-12-13)

Scope: delegated bubbling events, `closest` and containment guards, children added after listener registration, `CustomEvent` names and detail, and synchronous event dispatch. User-controlled content uses safe text APIs.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Content and interaction | **Implemented** | Added an analogy, twelve tappable word labels, four-step delegation model, thirteen line-by-line demo notes, two annotated examples, custom-detail prediction, interactive dynamic task list, quiz, bubbling custom-event exercise, hints and solution. |
| Event examples | **Pass in browser** | Firefox headless ran all 6 flows: delegated demo, late-added child, custom event payload, prediction, behavioral solution, and interactive add/remove. A new child was handled by the existing parent listener; taskremoved carried the correct label and updated the status region. |
| `flutter analyze` | **Pass** | No issues found after escaping JavaScript template strings in Dart source. |
| `flutter test` | **Pass** | All 51 tests passed, including Level 5 Module 3 metadata assertions. |
| Pixel 3a / Android checks | **Not Tested** | Device checks remain deferred until all curriculum modules are authored. |
| Debug/release APK with Level 5 Module 3 | **Not Tested** | APK builds and device checks are deferred until the complete curriculum is authored. |

**Historical next step (completed):** author Level 6 Module 1 (`Browser Storage & Cookies`). It was completed together with Level 6 Modules 2–4 on 2026-12-16; see that section below.

## Pixel 3a smoke check (2026-12-13)

This check was performed at the user's request before Levels 6–9 are authored. It covers the current debug build and Level 5 Module 3 flow, not the complete curriculum.

| Check | Result | Evidence |
| :--- | :--- | :--- |
| Debug APK build | **Pass** | Built `build/app/outputs/flutter-apk/app-debug.apk` with JDK 17. |
| Install | **Partial** | `flutter install` unexpectedly reported `Uninstalling old version` and installed the existing `app-release.apk`. I stopped treating that as a data-preserving install and updated with `adb install -r build/app/outputs/flutter-apk/app-debug.apk`, which returned `Success`. The dashboard showed 15% mastery before the on-device prediction; whether all pre-existing app data survived the uninstall cannot be confirmed. |
| App launch and offline workspace | **Pass** | Pixel 3a, Android 12/API 32, WebView 158.0.8127.94. Dashboard finished loading; no app-specific fatal exception appeared in the inspected logs. |
| Curriculum and lesson navigation | **Pass** | Level 5 Modules 1–3 appeared in the Curriculum list. Module 3 introduction opened; tapping an underlined `event` word showed its definition. |
| Prediction feedback | **Pass** | Selecting the correct `3` answer and checking it advanced mastery from 15% to 40%. |
| Offline lesson experiment | **Pass** | The Run action sent the Module 3 project to Sandbox Prototype. The sandbox reported `Delegate Actions and Send App Events` completed cleanly (generation 0, recoveries 0). In its WebView, Add task created Task 1 and Remove deleted it and displayed `Removed Task 1`. No stale `runId` warning appeared in this run. |
| Small-screen code readability | **Pass after fix** | The lesson code block now wraps to the available width. Rebuilt with JDK 17, installed with `adb install -r`, and reopened a long highlighted example on the Pixel 3a; all lines were visible without horizontal scrolling. Tapping the underlined `const` label still opened its definition. |
| Airplane Mode / stale `runId` warning scenario | **Not Tested** | The app-specific old-stale-`runId` scenario was not exercised. |
| Release APK / complete curriculum | **Not Tested** | Levels 6–9 remain unauthored; release APK build and installation remain pending. |

The screen navigation, running lesson experiment, and narrow-screen code display work in this debug build on the Pixel 3a. The first Flutter install attempt reported uninstalling an old version, so survival of all data from before that attempt cannot be guaranteed. The subsequent `adb install -r` update did not clear data; existing Module 3 progress remained visible after the code-wrap rebuild. Airplane Mode, the old stale-`runId` warning scenario, light-theme rendering, and release installation remain untested.

## Level 6, phone performance and innovations (2026-12-16)

Scope: all four Level 6 modules, phone startup performance, curriculum search, and "Then vs now" book comparisons. The reference book (Easttom, *Learn JavaScript*, 2002) was re-read for Chapters 3, 6, 7, 8 and 16. Every example is original and modernized.

### Level 6 content

| Module | Lesson (order) | Book link | Interactive experiment |
| :--- | :--- | :--- | :--- |
| 1 Browser Storage & Cookies | Remember Data with Storage and Cookies (27) | Ch. 8 | Welcome-back form + live local/session/cookie inspector; replaces the book's prompt/alert cookie greeting |
| 2 Time, URLs & Navigation | Dates, Time Zones, URLs and History (28) | Ch. 6–7 | Bookstore open-now widget for four time zones; search kept in the URL with `replaceState`/`pushState`/`popstate` |
| 3 Observers & Animation Timing | Watch the Page with Observers (29) | Ch. 4–5, 8 project | Lazy-loading shelf (IntersectionObserver), batched change log (MutationObserver), self-sizing layout (ResizeObserver), reduced-motion-aware rAF banner |
| 4 Dialogs, Permissions & Capabilities | Dialogs, Feature Detection, Permissions and Workers (30) | Ch. 3, 6, 16 | Live capability table, `<dialog>` instead of `confirm()`, clipboard and geolocation fallbacks, main-thread vs `worker.js` comparison |

Realistic details now taught explicitly: the book's `indexOf("name=")` cookie reader also matches `username=` (find-the-error exercise); its birthday example passes a 1–12 month to `setMonth` (off by one); `getYear()` returns 126 in 2026; 31 January + 1 month = 3 March; `document.cookie` never shows attributes or HttpOnly cookies; the lab CSP blocks `blob:` workers and string `setTimeout`.

### New app features

- **Then vs now cards** (`LegacyComparison`): 8 lessons (4 new, 4 existing: L1 What JS Is, L3 Timers, L4 Creating/Updating, L5 Event Basics) show the book-era pattern and the modern one behind an era toggle, then reveal the reasons for each change one at a time. Existing lessons' `contentVersion` was bumped; IDs are unchanged, so progress is kept.
- **Lesson search**: an offline search field on the Curriculum screen. Every query word must match; title matches rank first. Book chapters are searchable (for example "chapter 8").
- **Collapsible levels**: the Curriculum list is now lazy, shows per-level completion, and opens the level of the most recently opened lesson.
- **Experiment extra files**: `ExperimentPrompt.extraFiles` serves extra same-origin files (used for `worker.js`).

### Phone performance

Causes found: (1) the shell's `IndexedStack` built every tab at launch, including the Sandbox screen, which created an Android WebView (with its renderer process) and the loopback server before the dashboard was usable; (2) the code highlighter compiled a new keyword `RegExp` for every token on every rebuild; (3) dashboard queries ran one after another; (4) the catalog was re-sorted on each lookup.

Fixes: tabs build on first visit; the sandbox mounts only when the Sandbox tab or a lesson opens, and lesson runs wait up to 6 s for the WebView to attach (`waitUntilAttached`); highlighting uses precompiled patterns and is cached per code block and theme; dashboard reads are concurrent, with a shared in-flight `AppDatabase.open()`; lesson lookups use a cached ordered list and an id map.

Pixel 3a, Android 12, release arm64 APK, five cold starts each after a warm-up launch (medians). Renderer processes were counted only when bound to this app; an earlier count included another app's WebView and was discarded.

| Metric | Before (`220d170`) | After | Change |
| :--- | ---: | ---: | ---: |
| WebView renderer started at launch | yes | **no** | removed |
| App memory (PSS) 6 s after launch | 175.6 MB | **115.2 MB** | −34% |
| App CPU time in first 6 s | 1460 ms | **610 ms** | −58% |
| `am start -W` TotalTime (first frame) | 430 ms | 394 ms | −8% (near noise) |
| Release APK size (arm64 only) | — | 19.7 MB | vs 54.5 MB fat APK |

### Verification

| Check | Result | Evidence |
| :--- | :--- | :--- |
| `flutter analyze` | **Pass** | No issues. |
| `flutter test` | **Pass** | 65 tests (was 51). New: Level 6 structure and per-line annotation counts, contiguous catalog order, Then vs now coverage, search ranking/AND/chapter lookup, lazy sandbox mounting, curriculum search and collapsed levels, Then vs now toggle and reveal. |
| Level 6 snippets in Chromium | **Pass (30/30)** | Exported from the Dart sources and run over `http://127.0.0.1` in real-time Chromium (the Android WebView engine) through the DevTools protocol: every demo, worked example, prediction, exercise snippet and experiment, with scripted interactions. The app's own behavioral harness was generated for each code exercise: reference solutions pass and starter code fails. |
| Then vs now code | **Pass** | All JavaScript legacy/modern snippets pass `node --check` (one HTML-only snippet skipped). |
| Worker performance finding | **Fixed** | A loop written inline in `onmessage` took 6353 ms vs 296 ms on the main thread in Chromium; the same loop in a named function took 307 ms. `worker.js` now uses the shared `heavySum` function. |
| Release APK on Pixel 3a | **Pass (partial UI)** | Built, installed with `adb install -r` (progress kept: 9 lessons in progress). Cold start, drawer, the new Curriculum screen (30 lessons, collapsible levels, Level 3 auto-opened) were seen on device. |
| Level 6 lessons, Then vs now, search, sandbox runs on the Pixel | **Not Tested** | Device UI checks stopped when the phone was in use by another app; `uiautomator dump` also returned "null root node". Resume with: search "cookie" → open lesson → Predict → Run experiment → Explanation card → submit exercise 2 reference solution; repeat the Run for the capabilities lesson to see `worker.js` and the geolocation denial fallback. |
| Airplane Mode / release smoke of older content | **Not Tested** | Not rerun in this round. |

**Next exact step:** finish the Level 6 device checks listed above, then author Level 7 Module 1 (`ES Modules`). The sandbox already serves multi-file ES module projects.

## Visual restyle (2026-12-16)

Restyled to the look of a reference learning app on the test phone (light
theme, raspberry `#AD1457` app bar, outlined rose cards). Only the overall
style was followed; no assets or text were copied.

- Theme: solid raspberry app bar and status bar, pale rose outlined cards,
  serif reading text in lessons, dark editor-style code panels
  (Monokai-like colors, line numbers, wrapping kept for narrow screens).
- Drawer: raspberry header with round "JS" badge, flat destination list.
- Curriculum: numbered mauve circles on lesson cards, pill-shaped level banners.
- Lesson: raspberry title banner per stage, raspberry section headings;
  BLUE/PURPLE callouts use real blue and purple again.
- Dark mode still works; it uses the same brand with darker surfaces.
- Verified on the Pixel 3a (light mode): dashboard, drawer, curriculum, lesson
  intro and demonstration stage.

## JS Compiler (2026-12-16)

The "Sandbox Prototype" developer screen (three fixed demos, no editing) is
replaced by the **JS Compiler**, built on the `re_editor` package that was
already a dependency. The sandbox engine itself was working and is reused.

- Editor: syntax highlighting for JS/HTML/CSS/JSON, line numbers, auto-closing
  brackets, autocomplete for common browser APIs, undo/redo, touch
  copy/paste menu, and a key bar (indent, cursor arrows, brackets, quotes,
  `=>`, `${}`, `console.log();`). Honors the existing editor settings (font
  size, theme, word wrap, line numbers, syntax highlighting, autosave,
  default tab, auto-clear console).
- Projects: `main.js`, `index.html`, `styles.css` plus any added `.js`,
  `.html`, `.css` or `.json` files (ES module imports work; `fetch('./x.json')`
  works). Eight starter examples. Workspace autosaves on the device.
- Run → Console or Preview automatically. Console shows levels in colour,
  `+ms` since start, run time, error and warning counts, and a
  **Go to file:line** button that opens and selects the failing line.
- Console input runs commands in the live page (expression value is logged;
  statements fall back), protected by the watchdog.
- Inline `<script>` blocks are moved into files so they run under the CSP;
  inline `onclick=` attributes produce an explanatory warning.
- Preview shows lesson experiments too, with **Edit here** to copy them into
  the editor.
- Fixes: watchdog recovery message no longer logged twice; runtime errors no
  longer read "ReferenceError: Uncaught ReferenceError: …"; editor does not
  raise the keyboard on its own (package default `autofocus: true`).

Verification: `flutter analyze` clean, 77 tests pass. Every example was run
through the real `LoopbackSandboxServer` in headless Chromium (clicks, form
input, canvas pixels, fetch, loop guard, inline-script move, console-input
wrappers). On the Pixel 3a (release APK): editing, key bar, Run, console,
console input, ES-module preview with taps, error jump, and infinite-loop
recovery all confirmed.

Run follows the open file (fix, same day): a learner added `test.js` to the
DOM counter example and Run kept showing the counter, because Run always
started from `index.html` + `main.js` and nothing loaded the new file. Now a
`.js` file that no other file loads (checked through `<script src>` and
`import`) runs on its own in the page; files the page already loads still run
the whole project; an extra `.html` file is shown as the page. A hint above
the editor says which will happen. Verified in Chromium through the real
server and on the Pixel with the learner's own file (`3 52`).

Not yet checked on device: running a lesson experiment and using **Edit
here** (it needs a lesson whose prediction is already answered; the learner's
own progress was left untouched).

## Practice, store and earning features (2026-12-16)

The navigation drawer is now grouped into **Learn** (Dashboard, Curriculum,
JS Compiler), **Practice** (Quiz, Q&A, Programs), **Support the app** (Remove
ads, Rate the app, Share with friends, More apps) and **App** (Check for
updates, Settings, About & Privacy, onboarding, theme). Its header shows the
day streak and a PRO badge.

- **Quiz**: 80 original questions in 8 topics (values, control flow,
  functions, objects, classes, async, DOM, browser), 55 of them "what does
  this print?". Questions and options are shuffled; each answer shows an
  explanation. Results show the score, a new-best badge and a review of
  mistakes. Mixed challenge of 10 random questions. Best scores, accuracy and
  quiz counts are kept on the device.
- **Q&A**: 36 learner and interview questions in 6 categories, searchable
  (including hidden keywords), with code; 25 examples print a documented
  output and open in the JS Compiler.
- **Programs**: 35 programs in 6 categories (27 console programs, 8
  interactive pages such as a to-do list, tip calculator, stopwatch and
  theme toggle). Each has a summary, concepts, the code, numbered "How it
  works" steps and the expected output. **Run in JS Compiler** opens it as a
  project named after the program and runs it; the learner's previous
  project can be restored with **Undo**.
- **Streak**: lessons, quizzes, the daily challenge and programs count
  towards a daily streak (dashboard card and drawer header). Day changes use
  calendar dates, so daylight-saving days are handled.
- **Ads** (Google AdMob, test ids for now): consent through Google's UMP
  form; a banner under Dashboard, Curriculum, Quiz, Q&A and Programs only; a
  full-screen ad only after a finished quiz, at most every 2nd quiz and 4
  minutes apart; content rating capped at T. Ads start after the dashboard
  appears, and never for Pro learners.
- **Remove ads**: one-time Play Billing product `remove_ads`; purchases are
  acknowledged, remembered on the device and restored on start.
- **Rate / update / share / more apps**: the Rate button opens the listing;
  Google's review card appears automatically after a score of 80%+ (3+
  quizzes, at most every 60 days). Check for updates uses Play in-app
  updates, falling back to the listing for side-loaded builds.
- About & Privacy now explains ads, consent and purchases, shows the real
  version, and offers "Ad privacy choices" when required.
- Release builds sign with `android/key.properties` when present (debug key
  otherwise). Release lint is skipped because lint crashes while parsing two
  plugin sources (`in_app_purchase_android`, `webview_flutter_android`).
- Setup steps for the developer's own accounts: `docs/PUBLISHING.md`.

Verification: `flutter analyze` clean; 108 tests pass (new: streak and
review rules, premium purchase/restore/error with a fake store, ads consent
and frequency cap, content integrity, quiz flow, program and Q&A search and
"Run in JS Compiler", compiler Undo and pending launches, drawer actions).
Every quiz output question and Q&A output was run in Node 22 (0
mismatches); every console program's output was checked in Node (2 wrong
hand-written outputs fixed); all 8 interactive programs were driven in
headless Chromium through the real `LoopbackSandboxServer` (clicks, form
submits, inputs, timers, localStorage). Release APK: 24.0 MB (was 20.8 MB;
the ads, billing, review and update SDKs add about 3 MB). Installed on the
Pixel 3a.

Not verified: real ads, purchases, the review card and in-app updates need
the developer's AdMob and Play Console accounts and a Play-installed build;
the on-device walkthrough of the new screens is pending (the phone was in use).

Release crash fix (same day): the first release build with these features
crashed at launch ("Failed to create an instance of
androidx.work.impl.WorkDatabase"). The ads SDK brings WorkManager 2.7.0 and
Room 2.2.5, and R8 full mode removed constructors they create by reflection.
`android/app/proguard-rules.pro` now keeps them. Host tests could not catch
this because it only happens in the shrunk Android build. Verified on the
Pixel 3a: cold start 2.1 s with no crash; Programs → Guess the number → Run
in JS Compiler opened and ran the page. Test ads currently fail to load
(`Ad failed to load : 0`); the banner then takes no space.

Pixel 3a walkthrough (same day, release build): Dashboard streak card,
Quiz (a full 10-question topic: feedback, explanations, 70% result, mistake
review, best score saved), drawer sections, Q&A (expand, code, output),
Programs (search, detail, Run in JS Compiler, interactive Guess the number),
Remove ads (friendly message while the product does not exist), Check for
updates and About & Privacy all work. Fixed after the walkthrough: the
compiler's "Opened … / Undo" snackbar never went away (snackbars with an
action persist by default) and covered buttons on other screens; the quiz
stats card was white on light pink in dark mode; red/green review text was
too dark in dark mode; drawer action text was lighter than destinations;
doubled brackets in the update message. The sandbox attach wait now counts
steps instead of reading the wall clock, so tests can drive it. Ads could
not be checked: the phone had no internet connection
("Network is unreachable"), and Google's consent request failed for the
same reason.

Online device check (same day): with the phone online, Google's consent
check succeeded (`gdprApplies: 0`, no form needed in Rwanda), the test
banner showed under the Dashboard and Quiz, and the full-screen test ad
appeared after the 2nd quiz of the session and closed back to the results.
Ads had failed earlier because the phone's Private DNS was
`dns.adguard.com`, which resolves ad servers to 127.0.0.1; the app then
simply shows no ad space. Fixed: a banner that fails (offline, blocked, no
fill) now retries after 30 s, doubling to 5 minutes, and a consent check
that failed because the phone was offline is retried every 2 minutes (at
most 3 times); a learner's own consent choice is never re-asked. Verified on
the phone: after switching Private DNS to Automatic, the banner appeared
without restarting the app. Also verified: Q&A "Run in JS Compiler" (prints
`2 undefined`), Rate the app (opens the Play listing; "Item not found" until
published), More apps (Play search `pub:Muhirwa Jules`), Share (system share
sheet with the message). Not testable before publishing: real purchases,
Google's review card and in-app updates (they need a Play-installed build).

Send feedback (same day): new drawer item under "Support the app". A form
with four kinds (bug, idea, lesson/answer correction, other), a message (up
to 2000 characters) and optional app version, Android build and language
(shown before sending). Send opens the email app addressed to
`AppMetadata.supportEmail`, or the share sheet while no address is set.
Nothing is sent by the app itself; closing the share sheet keeps the message
("Not sent"). The privacy summary mentions it. Verified on the Pixel 3a
(share sheet, cancel keeps the text); 113 tests pass.

Security review (same day), on the Pixel 3a release build:
- Android surface: not debuggable (run-as refused), backups off, cleartext
  only to 127.0.0.1, only standard library receivers exported (DUMP-guarded),
  WebView remote debugging never enabled, no secrets in git, nothing
  sensitive in logcat.
- Compiler server: bound to 127.0.0.1 only; from another user on the phone
  every request without the random session token gets 403 (traversal and
  encoded traversal too), and POST gets 405. No servers pile up across runs.
- Sandbox escape: 16 attacks run in the real WebView from a throwaway copy
  (different package, removed afterwards). All were blocked: internet
  fetch, image beacon, WebSocket, file:// and content://, other localhost
  ports, the server without its token, remote import, eval and new Function,
  popups, inline scripts, form posts, forged bridge messages, leaving the
  page.
- Fixed: a cached "Remove ads" unlock was never checked again, so a refund
  kept ads off. Each start now asks Google Play (queryPastPurchases) and
  revokes only on a clear "not owned"; offline keeps Pro. 115 tests pass.
- Known and accepted: purchases are checked on the phone only (no server);
  eval is blocked by the sandbox's strict CSP by design.

## Glass sidebar (2026-12-21)

The navigation drawer is now a frosted glass panel modelled on the developer's
reference video; design and plan are in `docs/superpowers/`. Phones open it
from the menu button; screens 600dp and wider show a glass icon bar that
stretches into the same panel. The video's Projects became foldable Curriculum
levels and its Messages became a sliding "Support the app" page. Night mode is
a switch (following the system stays in Settings).

Checked with the release build on emulators: normal phone (Android 17, upright
and sideways, light and dark), small phone 360x640dp (also at 2x text), tablet
800x1280dp (both ways) and Android 9. Fixed from those checks: a hard edge in
the glow behind the icon bar, a stray back arrow while the bar was expanded,
too few icons on a sideways phone, and "Curriculum" breaking mid-word at 2x
text (this last fix is covered by a test, not rechecked on an emulator).

Pixel 3a (release build): the live blur took about 21 ms to draw per frame,
over the 16 ms budget, and 33% of frames were late (130 of 392 over 18 sidebar
movements). The glass now blurs one small snapshot of the page when the menu
opens and refreshes it when the theme or screen size changes: 5% late (27 of
499), none at 50 ms. The page is a scaffold of its own so the snapshot leaves
the menu out. Checked after that change: Dashboard, compiler and night mode on
the Pixel, and the tablet emulator both ways.

Known: on the Android 9 emulator the test ad loaded but its picture stayed
blank.

## Lesson page polish (2026-12-21)

Lessons printed their internal colour codes ("AMBER • WATCH FOR THIS") and
stage letters ("A •"), repeated a bright yellow block for every
misunderstanding, and showed raw backticks around code words. Labels are now
plain words, misunderstandings share one card, notes share one quiet style, and
`ProseText` shows code words as code (lessons, Curriculum descriptions, daily
challenge). A test opens every stage of every lesson and fails if colour names
or raw backticks come back. Checked on the Android 17 emulator in light and
dark, and at 360x640dp with 2x text.

The progress line moved off the app bar (its filled part had the bar's colour
in light mode, so it looked empty), the row of steps now glides to keep the
current step in view, and step names and footer buttons no longer clip at 2x
text.

## Emerald palette (2026-12-21)

The raspberry palette became the first one in the user's reference video:
Emerald `#0F5C45` for app bars, banners, headings and selections, White for
the page, and Tangerine `#F28C28` kept for the main button, the logo and
progress lines (with dark `#06281D` text, as white reaches only 2.4:1 on it).
The example programs' pages and the compiler templates use the same emerald.
`app_theme_test.dart` checks the colours, text contrast in light, dark and high
contrast, and that no pink is left in the source. Checked on the Android 17
emulator in light and dark: Dashboard, sidebar, lesson, Curriculum, compiler,
Quiz, Programs, a program and Support.

Launcher icon: Flutter's default logo was replaced by an emerald icon with a
tangerine "JS" and cursor bar, drawn by `tool/make_launcher_icons.py` (Roboto
Black): fixed icons for Android 7, an adaptive icon with a themable monochrome
layer for Android 8 and later, and a 512px Play Store icon at
`android/app/src/main/ic_launcher-playstore.png`. Seen in the Android 17
emulator's app list and recent apps.

## Large text on small phones (2026-12-21)

Testing on the small-phone emulator at 2x text found rows that squeezed text
to one letter per line or broke words mid-word: the daily challenge title,
Dashboard and Quiz stats, the Mixed challenge card, every Programs item, the
Settings theme switch and its dropdowns. Stats now stack when their words do
not fit (`StatGroup`), side items move below the text from 1.3x text
(`usesLargeText`), the theme switch becomes a list, and dropdowns wrap.
`large_text_layout_test.dart` opens seven screens at 360dp wide with 1.5x and
2x text and fails on overflow or a word broken mid-word (serif text is skipped:
tests cannot load that font). Checked on emulators: small phone at 2x and 1x
text, tablet upright and sideways in light and dark (Dashboard, Curriculum, a
lesson), and Android 9 (Dashboard, sidebar, Curriculum, a lesson, the icon).

## Frosted glass Dashboard cards and review fixes (2026-12-21)

The Daily Challenge, Recommended Next Step and Recent Activity cards are
frosted glass (`GlassPanel`) over a still emerald backdrop with pools of light
(`AmbientBackground`). No live blur, so older phones stay smooth; a test checks
text contrast over every part of the backdrop, and high contrast gets solid
panels. Fixes from the cloud review, each with a test seen failing first:
the Night mode switch reads the saved setting (a quick second tap was lost
during the 450ms fade); the menu's glass waits for the fade to finish before
blurring the page again (it re-blurred every frame); the wide-screen icon bar
keeps its scroll place when the menu opens and shuts; the Q&A run button is
quiet, not tangerine (`AppTheme.quietButton`); templates saved before the
emerald colours no longer count as edited; `GlassStyle` compares by value.
The stat group now frees the text it measures (no test: the leak tracker does
not report that object).

## Review, backup, Inside JS and Level 9 (2026-12-21)

- **Spaced review.** Missed prediction and multiple-choice questions come back after 1, 3, 7 and 21 days. The Dashboard shows how many are due and the weak spots.
- **Backup and restore.** Settings → Storage & Data saves all progress to a file the learner chooses (Android's own save dialog), and restores it after checking the whole file.
- **Inside JS.** Ten step-by-step walkthroughs showing the call stack, memory, the waiting queues, the page tree and the console. Each matching lesson links to its walkthrough from the Mental model stage. Eight are run in Node by the tests; the two page walkthroughs were checked in Firefox.
- **Level 9: Advanced JavaScript.** Four lessons (now numbered 40–43): Debugging & Errors, Tests & Assertions, Performance & Memory, and Web Security (XSS, escaping, safe links, no eval, allowlists, CSP). Every demo, worked example and prediction is run in Node by `test/learning/level9_test.dart`. Each model answer passes the same harness the app uses, and each starter fails it. The four experiments were loaded in Firefox, and the security one in the app's WebView, where the sandbox's Content Security Policy blocks the injected handler as the lesson says.
- **Guided projects.** A new Projects screen offers three apps, each built in five steps: Race to 20 (a dice game, after Level 5), Flashcards (after Level 6) and The Little Bookshop (after Level 9, an original take on the book's bookstore). A step opens in the JS Compiler with a bar showing the step, its instructions and hints, and Check my work. Check my work runs the step's checks against the learner's real page in the sandbox and then offers the next step, keeping the learner's code. Progress is saved and included in backups. Every step was run in Firefox: our version passes all its checks, and the previous step's code fails at least one. Passing and failing checks were also confirmed in the app's WebView on the emulator.
- The die in Race to 20 shows a number in a die-shaped box, not the ⚀–⚅ characters, which many Android fonts cannot draw.
- Backups are now named from the same clock as the backup's own date.

## Levels 7 and 8, with libraries bundled offline (2026-12-22)

- **Level 7: Modules.** Four lessons, numbered 31–34: ES Modules (named and default exports, renaming, namespaces, read-only imports, missing exports), The Module Graph (each module runs once, depth-first order, live bindings, circular imports), Loading on Demand (`import()`, fallbacks, top-level `await`, `import.meta.url`) and CommonJS & Node.js (`require`, `module.exports`, the cache, copies versus live bindings, `node:` built-ins, interop). Lesson code shows several files with `// file:` markers; experiments run as real modules with their other files.
- **Experiments as modules.** "Run example in sandbox" used to load every experiment's `main.js` as a classic script, so `import` could not work. An experiment can now ask to run as a module (`useModules`); four Level 7 experiments and the Alpine one do, and a test requires it of any experiment that uses `import`, `export`, `import.meta` or top-level `await`. Others stay classic, as earlier lessons rely on classic behaviour.
- **Exercises with a page.** An exercise can now name its page markup, files already written, and whether `main.js` is a module (`ExercisePage`). The lesson shows them. Checks may use `await`; the harness waits for them.
- **Level 8: Libraries & Frameworks.** Five lessons, numbered 35–39: Using Libraries (Lodash), Dates with Day.js, Charts with Chart.js, Drawing with D3 & SVG, and Frameworks & Trade-offs (Alpine.js beside plain JavaScript). Each first builds a small plain version, then uses the library.
- **Libraries bundled.** `assets/vendor/` holds pinned copies (about 760 KB): Lodash 4.18.1, Day.js 1.11.23 with its relativeTime plugin, Chart.js 4.6.3, D3 7.9.2, and Alpine.js 3.17.6 (the CSP build, as a script and as a module). The sandbox server serves them at `vendor/…` with no internet; a file of the learner's own with the same name wins. Their licences (and those of @vue/reactivity and @vue/shared inside Alpine) are in `assets/vendor/licenses/` and on the About screen's licence page.
- **Under the sandbox's security rules:** no inline scripts and no eval, so Alpine uses its CSP build and lessons avoid `d3.csvParse` (which builds a function from a string).
- **Checks.** `test/learning/level7_test.dart` runs every Level 7 snippet and exercise in Node as real modules. `test/learning/level8_test.dart` runs the Lodash, Day.js and D3 snippets and exercises in Node with the bundled files; Chart.js, Alpine and the D3 DOM parts need a page. All 65 Level 7 and 8 pages (every demo, worked example, prediction, experiment, and each exercise's model answer and starter) were also run in Firefox under the app's exact security policy: every output matched, every model answer passed all its checks, every starter failed at least one. Full suite: 345 passing. On the phone emulator: Levels 7 and 8 in the curriculum (43 lessons), the Alpine experiment running in the real WebView from the bundled copy and updating when a book is removed, a D3 exercise and a Level 7 module exercise each failing as a starter and passing with a correct answer, and every library on the licence page.
- Not covered from the original plan: import maps, a build-tools module and an ecosystem map (see CONTENT_COVERAGE.md).

## Premium redesign (2026-12-22)

Built from the learner's mock-up (a dark navy header, a teal-to-emerald hero, emerald-to-lime main buttons, mint, blue and lavender stat cards, an indigo streak card, and a floating bottom bar). Everything is drawn in Flutter with no new packages and no network: the React Bits and Motion Primitives effects asked for (count-up numbers, filling bars, sliding highlights, staggered entrances, press feedback, soft glows) are rebuilt with Flutter's own animation widgets.

- **Colours.** `LabColors` holds the palette: navy, teal, emerald, mint, lime, lavender, blue, violet, indigo, flame, one colour per level, and the hero, header, action and streak gradients. Light pages are soft lavender; dark pages are deep navy-teal. Violet stays below hue 270 for the no-pink rule. The launcher icon keeps its approved colours.
- **Shared pieces** (`lib/core/widgets/lab_ui.dart`, `lab_art.dart`): soft rounded cards, the gradient button, count-up numbers, filling bars, a progress ring, staggered entrances, section headings, and drawn art (the logo, a floating editor window with orbit rings, a laptop, a flame). The art plays its loop a couple of times and then rests, so the app is not repainting all the time.
- **Header and navigation.** A navy header with the menu button, the logo, the app name and a sun-and-moon toggle. Phones get a floating bottom bar (Home, Lessons, Stats, Settings) whose underline slides to the page shown. Wide screens keep the side rail. Pages fade in.
- **Dashboard.** The hero's level button opens the learner's furthest level. Continue Learning shows the lesson opened last and its mastery, and opens it. The three stat cards (Completed, In Progress, Average Mastery) count up from the stored progress and open Stats. The streak card links to the quiz. Below them come review, the daily challenge and an Explore grid (Inside JS, JS Compiler, Projects, Programs, Q&A, Method guide). The old Recommended card is gone. Recent activity moved to Stats. Wide screens use two columns.
- **Stats** (new page): overall progress in a ring; day streak, quiz accuracy and quizzes done; mastery by level, each opening its level; review; recent activity.
- **Restyled:** Lessons (gradient header, level cards with coloured number tiles and progress bars), the lesson page (navy header, mastery pill, gradient stage titles), the quiz home and questions (indigo stats card, rounded options, a results ring), Settings section headings, and the drawer logo.
- **Accessibility.** Every animation stops under the system's reduce-motion setting. Text on the hero, header and streak gradients reaches 4.5:1 (the hero's bright end was darkened, and the light heading green deepened, to get there). The gradient buttons and theme toggle were found on the emulator to be unreadable to screen readers (merged into their card with no tap action). They are now their own buttons, with a test.
- **Checks.** 359 tests pass, including new ones for the Dashboard's real figures, Continue Lesson, the bottom bar's selected page, Stats per level, the theme toggle, reduced motion, wide screens and screen-reader buttons. On emulators (phone, small phone, tablet portrait and landscape, Android 9; light and dark): every Dashboard button and the bottom bar went where they should. With Wi-Fi and data off, the JS Compiler ran code and a lesson opened in full.

## Design review pass (2026-12-22)

A strict review of every screen against the mock-up, on the phone, small phone, tablet and Android 9 emulators, in light and dark.

- **Closer to the mock-up.** The hero's bolt tile sits beside the title and the editor picture beside the description. The level button and Offline Ready share one row on a normal phone (Offline Ready is now a smaller status pill, since it is not a button). Continue Learning shows the laptop on phones and a visible bar track, and its Mastery pill moves under the title when space is short. The stat cards have the mock-up's soft wave in their own colour, with their figures centred.
- **One main-button style.** Every filled main button, not only the Dashboard's, now wears the emerald-to-lime fill, through the theme. Disabled buttons stay grey, high contrast keeps a solid fill, and the red Stop and destructive confirm keep their red (`AppTheme.plainBackground`). Lesson Continue and Check prediction, the quiz's Start, Next question and Try again, the review's buttons and the daily challenge's Check Prediction use the gradient button.
- **Answer choices.** The lesson's prediction and exercise choices, the review and the daily challenge now use the same rounded tiles as the quiz (`ChoiceTile`), which turn emerald when picked. Their logic is unchanged.
- **Consistent pages.** The Inside JS walkthroughs, program and project details, feedback and Remove ads share the header's sheen and the page background. The Lessons search is a rounded pill like Q&A's and Programs'. Module headings use the interface font. Long predict questions use a smaller title. Stats shows the day streak and best streak as separate tiles, in two rows of two.
- **Navigation names.** The menu said Dashboard and Curriculum where the bottom bar said Home and Lessons. Both now say Home and Lessons.
- **Small phones.** The bottom bar slides away while a page scrolls down and comes back on the first scroll up or a page change, giving the content its room. It never hides while a screen reader is on.
- **Wide screens.** Pages other than the Dashboard and the compiler keep a readable width (960) instead of stretching edge to edge. The lesson header shows only the mastery figure, so the title keeps its room.
- **Performance.** A test checks that once a page has settled nothing keeps animating (the art plays a few loops and rests), so an idle screen costs no frames.
- **Fixed on the way:** the choice tile hid its own press ripple.
- **Not changed:** the banner uses Google's large adaptive size, a monetisation choice. On small phones it takes a lot of room; left for the owner to decide.
- **Checks.** 367 tests pass, with new ones for the button theme, the choice tile, the hero row, matching names, settling, hide-on-scroll (and the screen-reader exception) and readable width.

## Feedback goes to onight252@gmail.com (2026-12-22)

- **How it was sent before:** the screen built a subject and body and tried a `mailto:` link to `AppMetadata.supportEmail`. That address was empty, so every message went through Android's share sheet, where the learner could send it to any app or person.
- **Now:** `supportEmail` is onight252@gmail.com and the share-sheet fallback is gone. Send opens the learner's email app (Gmail, if installed) with the To line, subject and body filled in. The message is delivered when the learner presses Send there, from their own address, so a reply goes straight back to them. The app has no server and holds no passwords or keys.
- **What the email contains:** subject "JS First Principles & DOM Lab feedback: <category>"; body starting with "Category: …" and "Sent: <date and time> (UTC±hh:mm)", then the message, then the app and Android versions if the learner leaves that option on. The app stores no name or email for learners, so neither is added; the sender address identifies them.
- **Status messages:** when the email app opens, "Thank you! Your email app is open with your message. Press Send there to deliver it." (the app cannot see the final Send, so it does not claim the email was sent). When no email app can be opened, "Not sent: no email app could be opened. Your message is kept.", with a Copy button that copies the whole email, addressed.
- The privacy summary (point 6) and `docs/PUBLISHING.md` now describe this.
- **Checks:** tests cover the body (category, date, message, details), the failure message and Copy, and the `mailto:` encoding (address, spaces as %20, `& ? # = %` and accents inside the text). 367 tests pass. On the phone emulator, Send opened Gmail's compose screen with a `mailto:` link to the address.
- **Message kept after Send (2026-12-22).** On the Pixel, Send opened Android's "Open with" menu (Gmail or Outlook). The app cannot tell whether the learner picks an app or closes that menu, so the form no longer clears after Send: the message stays until the learner leaves the feedback screen.
