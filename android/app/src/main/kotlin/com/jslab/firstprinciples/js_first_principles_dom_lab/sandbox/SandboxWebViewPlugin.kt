package com.jslab.firstprinciples.js_first_principles_dom_lab.sandbox

import android.content.Context
import android.os.Build
import androidx.webkit.WebViewCompat
import androidx.webkit.WebViewFeature
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

/**
 * Registers the isolated Android SandboxWebView PlatformView and WebView capability inspection channel.
 */
class SandboxWebViewPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private var applicationContext: Context? = null
    private var capabilityChannel: MethodChannel? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        val messenger = binding.binaryMessenger

        capabilityChannel = MethodChannel(
            messenger,
            "com.jslab.firstprinciples/sandbox_capabilities",
        ).also { it.setMethodCallHandler(this) }

        binding.platformViewRegistry.registerViewFactory(
            "com.jslab.firstprinciples/sandbox_webview",
            SandboxWebViewFactory(messenger),
        )
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        capabilityChannel?.setMethodCallHandler(null)
        capabilityChannel = null
        applicationContext = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getCapabilities" -> {
                val ctx = applicationContext
                if (ctx == null) {
                    result.error("NO_CONTEXT", "Application context unavailable", null)
                    return
                }
                val pkg = WebViewCompat.getCurrentWebViewPackage(ctx)
                val sdkInt = Build.VERSION.SDK_INT
                result.success(
                    mapOf(
                        "sdkInt" to sdkInt,
                        "release" to Build.VERSION.RELEASE,
                        "webViewAvailable" to (pkg != null),
                        "webViewPackageName" to (pkg?.packageName ?: ""),
                        "webViewVersionName" to (pkg?.versionName ?: ""),
                        "supportsOnRenderProcessGone" to (sdkInt >= Build.VERSION_CODES.O),
                        "supportsMultiProcess" to (sdkInt >= Build.VERSION_CODES.O),
                        "supportsRendererTerminate" to
                            WebViewFeature.isFeatureSupported(WebViewFeature.WEB_VIEW_RENDERER_TERMINATE),
                        "supportsRendererClient" to
                            WebViewFeature.isFeatureSupported(WebViewFeature.WEB_VIEW_RENDERER_CLIENT_BASIC_USAGE),
                        "supportsSafeBrowsing" to
                            WebViewFeature.isFeatureSupported(WebViewFeature.SAFE_BROWSING_ENABLE),
                    ),
                )
            }
            else -> result.notImplemented()
        }
    }
}

private class SandboxWebViewFactory(
    private val messenger: BinaryMessenger,
) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context, viewId: Int, args: Any?): PlatformView {
        @Suppress("UNCHECKED_CAST")
        val creationParams = args as? Map<String, Any?>
        return SandboxWebViewPlatformView(context, messenger, viewId, creationParams)
    }
}
