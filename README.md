# JS First Principles & DOM Lab

An offline-first Flutter Android learning app for understanding JavaScript behavior from first principles.

Developer: **Muhirwa Jules**

## Current implementation

The app includes the Phase 2 foundation and Levels 1–6 of the curriculum (30 lessons):

- Offline onboarding, dashboard, settings, themes, and local SQLite learning data.
- Nine Level 1 lessons across five modules, from JavaScript runtimes and syntax through operators, control flow, functions, collections, and error handling.
- Seven-stage lessons: Introduction, Mental Model, Demonstration, Predict, Experiment, Explanation, and Assessment.
- Prediction-before-result flow, progressive exercise hints, reference solutions, local assessment attempts, and mastery-based lesson progress.
- JS Compiler: an offline editor for JavaScript, HTML and CSS with syntax highlighting, line numbers, autocomplete, undo/redo, a coding key bar, multiple files (ES modules), starter examples, a console with clickable error locations and a live-page command input, and a tappable live preview. Code is saved on the device.
- Step-through mental models, concept analogies, syntax-colored and tappable code terms, line-by-line notes, and expandable worked examples with expected output.
- Level 6 Browser APIs: storage and cookies, dates/time zones/URLs/history, observers and animation timing, dialogs/permissions/Web Workers.
- **Then vs now** cards that contrast the 2002 reference book's techniques with current practice, revealed one reason at a time.
- Offline lesson search and collapsible levels on the Curriculum screen.
- **Frosted glass sidebar**: a floating panel that blurs the page behind it, with a gliding selection pill, lesson search, Curriculum levels that fold open, a Support page that slides in, and a Night mode switch. Screens 600dp and wider (tablets, phones on their side) get a glass icon bar that stretches into the same panel.
- **Practice from the sidebar**: a Quiz (8 topics × 10 questions plus a mixed challenge, instant explanations, best scores, mistake review), Q&A (36 searchable questions in 6 categories, most with runnable examples), and Programs (35 explained programs, from Hello World to interactive pages, that open and run in the JS Compiler with one tap and an Undo).
- Daily streak on the dashboard and in the sidebar.
- **Earning and store features**: banner ads on browsing screens and an occasional ad after quizzes (Google AdMob with consent), a one-time "Remove ads" purchase (Google Play Billing, restored automatically), Rate the app, Share, More apps, and Check for updates (Play in-app updates). The ids are placeholders until the developer's own AdMob and Play Console accounts are connected; see [docs/PUBLISHING.md](docs/PUBLISHING.md).
- Faster phone startup: screens, the WebView sandbox and its local server are created on first use instead of at launch (on a Pixel 3a: −34% memory, −58% startup CPU).

Level 7–9 lesson content, the DOM inspector, and event inspector are later implementation steps. Behavioral code exercises use the Android sandbox and have not yet been verified on a built Android app.

## Requirements

- Flutter 3.50.3 and Dart 3.14.3 (the versions used for the current checks).
- JDK 17 (Android Gradle builds use `/usr/lib/jvm/java-17-openjdk-amd64` on the current Ubuntu host).
- Android SDK at `/usr/lib/android-sdk`, including Command-line Tools 13.0, platforms 35/36, Build Tools 36.0.0, NDK 28.2.13676358, and CMake 3.22.1.
- An Android device or emulator for live WebView and sandbox verification.

## Run and verify

From this directory:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --debug
# Smaller, faster release build for 64-bit phones such as the Pixel 3a:
flutter build apk --release --target-platform android-arm64
```

On 2026-12-12, the current source passed `flutter analyze` and all 30 Flutter tests. The enriched Module 1 JavaScript examples were executed with Node.js, including syntax-error and automatic-semicolon-insertion cases. The updated debug APK built and was installed on the connected Google Pixel 3a (Android 12 / API 32; WebView 158.0.8127.94) without uninstalling the app or clearing its data. The learner and direct device inspection verified both lesson introductions, a tappable token definition, diagram stepping, expandable outputs, the second lesson prediction gate/feedback, and its sandbox output from the local server. A semantic-color contrast fix is included in the latest APK but still needs visual confirmation on-device; Airplane Mode verification of this latest APK is also outstanding. The release APK was built and checked on the Pixel before this Module 1 update; rebuild it to verify these latest changes in release mode. See `PROGRESS.md` for remaining Module 1 checks; Level 2 has not started.

## Project structure

- `lib/features/learning/domain/` — lesson, exercise, and mastery models.
- `lib/features/learning/data/level1/` … `level6/` — bundled lessons by level.
- `lib/features/learning/presentation/` — curriculum and seven-stage lesson screens.
- `lib/core/database/` — SQLite schema, migrations, and learning repositories.
- `lib/features/sandbox/` — loopback server, message validation, loop guard, and Android WebView bridge.
- `lib/features/sandbox_prototype/` — the JS Compiler screen, its examples and saved workspace.
- `test/` — learning, database, sandbox, settings, and widget tests.
- `docs/` — architecture and compatibility notes.

The full project requirements are in the sibling file `../js-dom-lab-final-prompt.md`.
