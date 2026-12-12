# Risks, Sandbox Limits & Android WebView Compatibility

## 1. Highest Technical Risk: Infinite Loops & Renderer Recovery (Section 13)

| Android API Level | WebView Process Model | OS Renderer Termination | Recovery Strategy |
| :--- | :--- | :--- | :--- |
| **API 24–25 (Android 7.0–7.1)** | Single-process WebView by default | Unavailable (`onRenderProcessGone` added in API 26; `terminate()` in API 29) | **Primary:** `JsLoopGuard` injects `__jsLabTick()` into `while`, `for`, `do..while` loops before execution, aborting cleanly within `loopTimeoutMs`. **Secondary:** External Dart watchdog + `stopLoading()` + disposable WebView recreate. |
| **API 26–28 (Android 8.0–9.0)** | Multi-process renderer | `onRenderProcessGone` available; `WebViewRenderProcess.terminate()` unavailable | **Primary:** `JsLoopGuard` enabled by default (`requiresLoopGuardFallback == true`). **Secondary:** External Dart watchdog + `onRenderProcessGone` returns `true` (never crashes app) + disposable WebView recreation. |
| **API 29–36 (Android 10–16+)** | Isolated multi-process renderer | Full `WebViewRenderProcess.terminate()` + `WebViewRenderProcessClient` | **Primary:** External Dart watchdog + `terminateRenderer()` kills frozen OS renderer immediately; `onRenderProcessGone` returns `true`; Flutter increments `sandboxGeneration` to mount a fresh WebView while preserving all learner code. **Optional:** `JsLoopGuard` can also be toggled ON for fast educational timeout messages. |

### Documented Sandbox Limitations
1. **Not an OS security boundary:** Android WebView runs within the app's UID (or isolated renderer child process on API 26+). The sandbox relies on `WebSettings` lockdown (`allowFileAccess = false`, `allowContentAccess = false`), `shouldInterceptRequest` network filtering, CSP headers, a single size-capped `@JavascriptInterface`, and Dart-side schema validation.
2. **Untransformed tight-loop edge cases on API 24–28:** If a learner turns OFF `JsLoopGuard` on API 24–28 and runs `eval('while(true){}')` or `Function('while(true){}')()`, `eval` is blocked by default CSP (`script-src 'self'`, no `'unsafe-eval'`)! If `unsafe-eval` is ever enabled for a specific lesson, `JsLoopGuard` must remain forced ON on API < 29.
3. **Pure-JS vs DOM Code:** Loops inside DOM code must execute on the WebView main thread (`document` access). On API 24–25 without `JsLoopGuard`, synchronous infinite loops would freeze the WebView thread. Therefore, `JsLoopGuard` is enforced automatically whenever `!supportsRendererTerminate || sdkInt < 29`.

---

## 2. ES Module & WebView Compatibility (Sections 14–15)

- **Minimum Chromium/WebView for `<script type="module">`:** Chromium `61+`.
- **Detection:**
  1. `SandboxWebViewPlugin.getCapabilities()` reads `WebViewCompat.getCurrentWebViewPackage(context)` and parses the major WebView version.
  2. `__jslab_runtime.js` reports `'noModule' in HTMLScriptElement.prototype` via the `ready` bridge event.
- **Fallback:** When WebView is missing/disabled or older than Chromium 61, the UI surfaces a clear diagnostic banner instead of a blank screen and guides the learner to single-script mode or concept lessons.

---

## 3. Additional Phase 1 Verification Findings

- **`sqlite3` 3.9.3 native assets hook:** Dev-dependency `sqflite_common_ffi` pulled `sqlite3 3.9.3`, whose `build.dart` hook attempts to download `libsqlite3.x64.linux.so` from GitHub during `flutter test`. Removed `sqflite_common_ffi` from `pubspec.yaml` so `flutter test` runs 100% offline. Phase 2 database tests will use an abstract `DatabaseGateway` + clean in-memory/mocked SQLite testing or system `libsqlite3` configuration without remote downloads.
- **`material_ui` migration in Flutter 3.50.3:** `package:flutter/material.dart` emits deprecation info in Flutter `3.50.3`; the app imports `package:material_ui/material_ui.dart` cleanly with zero analyzer warnings.
