# Architecture — JS First Principles & DOM Lab

## 1. Environment & Toolchain Inspection (Phase 1)

- **Workspace status at start:** Empty directory (`/home/jules-muhirwa/JavaScript app/javascriptAPP`). Created fresh Flutter Android project (`--platforms android`).
- **Flutter / Dart SDK:** Flutter `3.50.3` (stable), Dart `3.14.3` at `/home/jules-muhirwa/develop/flutter`.
- **Gradle / Kotlin / Android Config:**
  - Android Gradle Plugin `9.3.1`, Kotlin Gradle Plugin `2.4.20`, Java `17` compatibility.
  - `minSdk = 24` (Android 7.0 Nougat — minimum supported by Flutter 3.50.3 and `androidx.webkit:webkit:1.15.0`).
  - `compileSdk = 36`, `targetSdk = 36`.
- **Host Toolchain Gap (Verified):**
  - `adb` is present (`/usr/bin/adb`), `/usr/lib/android-sdk` only contains `platform-tools`.
  - **Missing on current host:** Java/JDK (`java: command not found`), Android SDK `cmdline-tools`, Android SDK `platforms`/`build-tools`, Android emulator, and connected Android devices (`adb devices` empty).
  - **Impact:** Dart/Flutter static analysis, formatting, unit tests, and widget tests run and pass on Linux; Android APK compilation and live execution on minimum/newest Android devices require installing JDK + Android SDK `cmdline-tools` + an emulator or physical device.

---

## 2. Five-Layer Execution & App Architecture

```
+-------------------------------------------------------------------+
| 1. Native Flutter App (Riverpod 3.5.0 + Material 3 UI)            |
|    - Navigation, Lessons, Assessments, Inspectors, Watchdog       |
+---------------------------------+---------------------------------+
                                  |
+---------------------------------v---------------------------------+
| 2. Trusted Editor (re_editor 0.10.0 native Flutter widget)        |
|    - HTML, CSS, JS tabs; line numbers; syntax highlighting        |
+---------------------------------+---------------------------------+
                                  | VirtualProject + JsLoopGuard
+---------------------------------v---------------------------------+
| 3. Local Sandbox Server (LoopbackSandboxServer on 127.0.0.1:0)    |
|    - Ephemeral port + cryptographic session token + runId         |
|    - Strict MIME types (`application/javascript`) for ES modules  |
|    - Strict CSP, X-Content-Type-Options: nosniff, no-store        |
+---------------------------------+---------------------------------+
                                  | HTTP loopback (network_security_config)
+---------------------------------v---------------------------------+
| 4. Isolated Disposable Execution Environment (Android WebView)    |
|    - Custom Kotlin PlatformView (`SandboxWebViewPlatformView`)    |
|    - `shouldInterceptRequest` firewall + `onRenderProcessGone`    |
|    - `WebViewRenderProcess.terminate()` on API 29+                |
|    - `ValueKey(sandboxGeneration)` disposable recreation          |
+---------------------------------+---------------------------------+
                                  | Narrow JSON channel (__jsLabBridge)
+---------------------------------v---------------------------------+
| 5. Validated Communication Layer (SandboxMessageValidator)        |
|    - 64 KB native cap, JSON schema validation, active runId check |
|    - Bounded console log entries, heartbeat liveness monitoring   |
+-------------------------------------------------------------------+
```

---

## 3. Feature-Oriented Directory Structure

```text
android/app/src/main/
  AndroidManifest.xml                # allowBackup=false, networkSecurityConfig, INTERNET documented
  res/xml/network_security_config.xml# cleartext denied globally except 127.0.0.1 loopback
  kotlin/.../
    MainActivity.kt                  # registers SandboxWebViewPlugin
    sandbox/
      SandboxWebViewPlugin.kt        # PlatformViewFactory + capability inspection channel
      SandboxWebViewPlatformView.kt  # hardened WebSettings, firewall, onRenderProcessGone, terminate

lib/
  main.dart
  app.dart
  features/
    sandbox/
      domain/
        virtual_file.dart            # VirtualFile, VirtualProject, path normalization & size caps
        module_resolver.dart         # relative ES module path resolver & diagnostics
        js_loop_guard.dart           # line-preserving JS lexer loop-budget instrumenter
        sandbox_message.dart         # strict bridge payload validator & bounds
        sandbox_capabilities.dart    # Android API & WebView capability descriptor
      data/
        loopback_sandbox_server.dart # 127.0.0.1 HTTP server + __jslab_runtime.js prelude
        android_sandbox_bridge.dart  # MethodChannel/EventChannel gateway + test interface
      application/
        sandbox_watchdog_controller.dart # Riverpod Notifier: watchdog, Stop, recovery
      presentation/
        sandbox_webview_widget.dart  # Disposable PlatformViewLink keyed by sandboxGeneration
    sandbox_prototype/
      presentation/
        prototype_lab_screen.dart    # Phase 1 verification screen

test/
  sandbox/                           # Unit tests for resolver, loop guard, server, validator, watchdog
  widget/                            # Widget tests for PrototypeLabScreen
```

---

## 4. Key Architectural Decisions & Dependency Audit

| Area | Chosen Solution | Version | Justification & Audit |
| :--- | :--- | :--- | :--- |
| **State Management & DI** | `flutter_riverpod` | `^3.5.0` | Compile-safe providers, `ProviderContainer` / `ProviderScope` overrides for unit & widget testing without `BuildContext` coupling. |
| **Material Design** | `material_ui` | `^1.13.0` | Required by Flutter `3.50.3` (where `package:flutter/material.dart` is marked deprecated after `v3.47.0`). |
| **WebView Sandbox** | Custom Kotlin `SandboxWebViewPlatformView` + `androidx.webkit:webkit:1.15.0` | Native | `webview_flutter_android 4.14.1` does not expose `onRenderProcessGone` or `shouldInterceptRequest`; `flutter_inappwebview 6.1.5` has stale 2024 Gradle/AGP 8.0 targets. Direct Kotlin PlatformView gives complete API 24–36 control. |
| **Code Editor** | `re_editor` | `^0.10.0` | Native Flutter multi-line editor (`re_highlight`) instead of a second WebView (CodeMirror 6), saving ~60–120 MB RAM on low-end devices and avoiding Android WebView IME/selection conflicts. |
| **Local Persistence (Phase 2+)** | `sqflite` + `shared_preferences` | `^2.4.7`, `^2.5.6` | Uses Android OS SQLite directly with zero native-assets GitHub binary downloads (unlike `sqlite3 3.9.3` / EOL `sqlite3_flutter_libs`). Zero telemetry or network dependencies. |
| **ES Modules & Virtual Files** | `LoopbackSandboxServer` (`127.0.0.1`) | `dart:io` | Serves real `application/javascript` MIME types over `http://127.0.0.1:<port>/<token>/<runId>/` with CSP headers. Avoids `file://` and avoids regex import rewriting. |

### Privacy & Offline Audit (Phase 1 Dependencies)
- **Telemetry / Analytics / Ads / Remote Fonts:** None.
- **Network Access:** `INTERNET` permission is declared only for the `127.0.0.1` loopback socket on Android and future optional online exercises. `network_security_config.xml` blocks cleartext traffic to all external hosts, and `SandboxWebViewPlatformView.shouldInterceptRequest` blocks external requests by default.
- **Auto Backup:** `android:allowBackup="false"` prevents silent cloud backups; Phase 7 will implement explicit local file export/import.
