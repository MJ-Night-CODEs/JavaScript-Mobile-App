# JS First Principles & DOM Lab

An offline-first Flutter Android learning app for understanding JavaScript behavior from first principles.

Developer: **Muhirwa Jules**

## Current implementation

The app includes the Phase 2 foundation and the Level 1 curriculum, with Module 1 enriched in this update:

- Offline onboarding, dashboard, settings, themes, and local SQLite learning data.
- Nine Level 1 lessons across five modules, from JavaScript runtimes and syntax through operators, control flow, functions, collections, and error handling.
- Seven-stage lessons: Introduction, Mental Model, Demonstration, Predict, Experiment, Explanation, and Assessment.
- Prediction-before-result flow, progressive exercise hints, reference solutions, local assessment attempts, and mastery-based lesson progress.
- A local WebView sandbox prototype for running lesson experiments on Android.
- Module 1 adds step-through mental models, a concept analogy, syntax-colored and tappable code terms, line-by-line notes, and expandable worked examples with expected output.

Level 2–9 lesson content and the full editor, DOM inspector, and event inspector are later implementation steps. Behavioral code exercises use the Android sandbox and have not yet been verified on a built Android app.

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
```

On 2026-12-12, the current source passed `flutter analyze` and all 30 Flutter tests. The enriched Module 1 JavaScript examples were executed with Node.js, including syntax-error and automatic-semicolon-insertion cases. The updated debug APK built and was installed on the connected Google Pixel 3a (Android 12 / API 32; WebView 158.0.8127.94) without uninstalling the app or clearing its data. The learner and direct device inspection verified both lesson introductions, a tappable token definition, diagram stepping, expandable outputs, the second lesson prediction gate/feedback, and its sandbox output from the local server. A semantic-color contrast fix is included in the latest APK but still needs visual confirmation on-device; Airplane Mode verification of this latest APK is also outstanding. The release APK was built and checked on the Pixel before this Module 1 update; rebuild it to verify these latest changes in release mode. See `PROGRESS.md` for remaining Module 1 checks; Level 2 has not started.

## Project structure

- `lib/features/learning/domain/` — lesson, exercise, and mastery models.
- `lib/features/learning/data/level1/` — bundled Level 1 lessons.
- `lib/features/learning/presentation/` — curriculum and seven-stage lesson screens.
- `lib/core/database/` — SQLite schema, migrations, and learning repositories.
- `lib/features/sandbox/` — loopback server, message validation, loop guard, and Android WebView bridge.
- `test/` — learning, database, sandbox, settings, and widget tests.
- `docs/` — architecture and compatibility notes.

The full project requirements are in the sibling file `../js-dom-lab-final-prompt.md`.
