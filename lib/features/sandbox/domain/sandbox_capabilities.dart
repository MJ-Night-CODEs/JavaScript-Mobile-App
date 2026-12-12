import 'package:flutter/foundation.dart';

/// Describes the runtime capabilities of the host Android WebView package.
@immutable
class SandboxCapabilities {
  const SandboxCapabilities({
    required this.sdkInt,
    required this.release,
    required this.webViewAvailable,
    required this.webViewPackageName,
    required this.webViewVersionName,
    required this.supportsOnRenderProcessGone,
    required this.supportsMultiProcess,
    required this.supportsRendererTerminate,
    required this.supportsRendererClient,
    required this.supportsSafeBrowsing,
  });

  factory SandboxCapabilities.fromMap(Map<Object?, Object?> map) {
    return SandboxCapabilities(
      sdkInt: (map['sdkInt'] as int?) ?? 0,
      release: (map['release'] as String?) ?? 'unknown',
      webViewAvailable: (map['webViewAvailable'] as bool?) ?? false,
      webViewPackageName: (map['webViewPackageName'] as String?) ?? '',
      webViewVersionName: (map['webViewVersionName'] as String?) ?? '',
      supportsOnRenderProcessGone:
          (map['supportsOnRenderProcessGone'] as bool?) ?? false,
      supportsMultiProcess: (map['supportsMultiProcess'] as bool?) ?? false,
      supportsRendererTerminate:
          (map['supportsRendererTerminate'] as bool?) ?? false,
      supportsRendererClient: (map['supportsRendererClient'] as bool?) ?? false,
      supportsSafeBrowsing: (map['supportsSafeBrowsing'] as bool?) ?? false,
    );
  }

  /// Fallback descriptor used in unit/widget tests or non-Android host runs.
  const SandboxCapabilities.simulated({
    this.sdkInt = 35,
    this.release = '15',
    this.webViewAvailable = true,
    this.webViewPackageName = 'com.google.android.webview',
    this.webViewVersionName = '130.0.0.0',
    this.supportsOnRenderProcessGone = true,
    this.supportsMultiProcess = true,
    this.supportsRendererTerminate = true,
    this.supportsRendererClient = true,
    this.supportsSafeBrowsing = true,
  });

  final int sdkInt;
  final String release;
  final bool webViewAvailable;
  final String webViewPackageName;
  final String webViewVersionName;
  final bool supportsOnRenderProcessGone;
  final bool supportsMultiProcess;
  final bool supportsRendererTerminate;
  final bool supportsRendererClient;
  final bool supportsSafeBrowsing;

  /// Older Android versions (API 24–28) lack [WebViewRenderProcess.terminate],
  /// so the AST/lexer loop-budget guard acts as the mandatory primary protection.
  bool get requiresLoopGuardFallback =>
      !supportsRendererTerminate || sdkInt < 29;

  /// Parses major Chromium/WebView version (ES modules require Chromium >= 61).
  int? get webViewMajorVersion {
    final firstSegment = webViewVersionName.split('.').firstOrNull;
    if (firstSegment == null || firstSegment.isEmpty) return null;
    return int.tryParse(firstSegment);
  }

  bool get supportsEsModulesByVersion {
    final major = webViewMajorVersion;
    if (major == null) {
      return true; // Optimistic if unknown; verified at runtime.
    }
    return major >= 61;
  }
}
