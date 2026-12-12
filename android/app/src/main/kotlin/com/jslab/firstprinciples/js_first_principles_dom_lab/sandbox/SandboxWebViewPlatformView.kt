package com.jslab.firstprinciples.js_first_principles_dom_lab.sandbox

import android.annotation.SuppressLint
import android.content.Context
import android.graphics.Bitmap
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.View
import android.webkit.ConsoleMessage
import android.webkit.CookieManager
import android.webkit.JavascriptInterface
import android.webkit.RenderProcessGoneDetail
import android.webkit.WebChromeClient
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebSettings
import android.webkit.WebStorage
import android.webkit.WebView
import android.webkit.WebViewClient
import androidx.annotation.RequiresApi
import androidx.webkit.WebViewCompat
import androidx.webkit.WebViewFeature
import androidx.webkit.WebViewRenderProcess
import androidx.webkit.WebViewRenderProcessClient
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.platform.PlatformView
import java.io.ByteArrayInputStream

/**
 * Hardened, disposable Android WebView PlatformView for executing untrusted learner HTML/CSS/JS.
 */
class SandboxWebViewPlatformView(
    context: Context,
    messenger: BinaryMessenger,
    viewId: Int,
    creationParams: Map<String, Any?>?,
) : PlatformView, MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val mainHandler = Handler(Looper.getMainLooper())
    private val methodChannel = MethodChannel(
        messenger,
        "com.jslab.firstprinciples/sandbox_webview_$viewId",
    )
    private val eventChannel = EventChannel(
        messenger,
        "com.jslab.firstprinciples/sandbox_webview_events_$viewId",
    )

    private var eventSink: EventChannel.EventSink? = null
    private var webView: WebView? = null
    private val fallbackView = View(context)
    private var disposed = false

    @Volatile
    private var allowedOriginPrefix: String =
        (creationParams?.get("allowedOriginPrefix") as? String) ?: ""

    @Volatile
    private var allowExternalNetwork: Boolean =
        (creationParams?.get("allowExternalNetwork") as? Boolean) ?: false

    init {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
        webView = createHardenedWebView(context)
    }

    @SuppressLint("SetJavaScriptEnabled", "JavascriptInterface")
    private fun createHardenedWebView(context: Context): WebView {
        val view = WebView(context)
        val settings = view.settings
        settings.javaScriptEnabled = true
        settings.domStorageEnabled = true
        settings.databaseEnabled = false
        settings.allowFileAccess = false
        settings.allowContentAccess = false
        @Suppress("DEPRECATION")
        settings.allowFileAccessFromFileURLs = false
        @Suppress("DEPRECATION")
        settings.allowUniversalAccessFromFileURLs = false
        settings.javaScriptCanOpenWindowsAutomatically = false
        settings.setSupportMultipleWindows(false)
        @Suppress("DEPRECATION")
        settings.setGeolocationEnabled(false)
        settings.mixedContentMode = WebSettings.MIXED_CONTENT_NEVER_ALLOW
        settings.cacheMode = WebSettings.LOAD_NO_CACHE
        settings.builtInZoomControls = false
        settings.displayZoomControls = false
        settings.useWideViewPort = true
        settings.loadWithOverviewMode = true

        // Disable downloads and file/intent triggers from untrusted code.
        view.setDownloadListener { url, _, _, _, _ ->
            emitEvent(
                "networkBlocked",
                mapOf(
                    "url" to url,
                    "reason" to "Downloads are disabled in the sandbox.",
                ),
            )
        }

        // Single narrow bridge method; Dart validates all incoming payloads.
        view.addJavascriptInterface(SandboxJsBridge(), "__jsLabBridge")

        view.webViewClient = object : WebViewClient() {
            override fun onPageStarted(view: WebView?, url: String?, favicon: Bitmap?) {
                emitEvent("pageStarted", mapOf("url" to (url ?: "")))
            }

            override fun onPageFinished(view: WebView?, url: String?) {
                emitEvent("pageFinished", mapOf("url" to (url ?: "")))
            }

            override fun shouldOverrideUrlLoading(
                view: WebView?,
                request: WebResourceRequest?,
            ): Boolean {
                val targetUrl = request?.url?.toString() ?: return true
                if (isAllowedNavigationUrl(targetUrl)) {
                    return false
                }
                emitEvent(
                    "networkBlocked",
                    mapOf(
                        "url" to targetUrl,
                        "reason" to "Top-level navigation outside the sandbox is blocked.",
                    ),
                )
                return true
            }

            override fun shouldInterceptRequest(
                view: WebView?,
                request: WebResourceRequest?,
            ): WebResourceResponse? {
                val url = request?.url?.toString() ?: return blockedResponse("Empty URL")
                if (isAllowedResourceUrl(url)) {
                    return null
                }
                emitEvent(
                    "networkBlocked",
                    mapOf(
                        "url" to url,
                        "reason" to "External or local-file request blocked by offline sandbox policy.",
                    ),
                )
                return blockedResponse("Blocked by JS First Principles Offline Sandbox")
            }

            override fun onReceivedError(
                view: WebView?,
                request: WebResourceRequest?,
                error: WebResourceError?,
            ) {
                if (request?.isForMainFrame == true) {
                    emitEvent(
                        "pageError",
                        mapOf(
                            "url" to (request.url?.toString() ?: ""),
                            "description" to (error?.description?.toString() ?: "WebView load error"),
                            "errorCode" to (error?.errorCode ?: -1),
                        ),
                    )
                }
            }

            @RequiresApi(Build.VERSION_CODES.O)
            override fun onRenderProcessGone(
                view: WebView?,
                detail: RenderProcessGoneDetail?,
            ): Boolean {
                val didCrash = detail?.didCrash() ?: false
                val priority = detail?.rendererPriorityAtExit() ?: -1
                emitEvent(
                    "rendererGone",
                    mapOf(
                        "didCrash" to didCrash,
                        "rendererPriorityAtExit" to priority,
                    ),
                )
                // Returning true prevents Android from killing the host Flutter process.
                mainHandler.post { cleanupWebView() }
                return true
            }
        }

        view.webChromeClient = object : WebChromeClient() {
            override fun onConsoleMessage(consoleMessage: ConsoleMessage?): Boolean {
                if (consoleMessage != null) {
                    emitEvent(
                        "consoleMessage",
                        mapOf(
                            "level" to consoleMessage.messageLevel().name,
                            "message" to consoleMessage.message(),
                            "sourceId" to consoleMessage.sourceId(),
                            "lineNumber" to consoleMessage.lineNumber(),
                        ),
                    )
                }
                return true
            }
        }

        if (WebViewFeature.isFeatureSupported(WebViewFeature.WEB_VIEW_RENDERER_CLIENT_BASIC_USAGE)) {
            WebViewCompat.setWebViewRenderProcessClient(
                view,
                object : WebViewRenderProcessClient() {
                    override fun onRenderProcessUnresponsive(
                        view: WebView,
                        renderer: WebViewRenderProcess?,
                    ) {
                        emitEvent("rendererUnresponsive", emptyMap())
                    }

                    override fun onRenderProcessResponsive(
                        view: WebView,
                        renderer: WebViewRenderProcess?,
                    ) {
                        emitEvent("rendererResponsive", emptyMap())
                    }
                },
            )
        }

        return view
    }

    private fun isAllowedNavigationUrl(url: String): Boolean {
        if (url == "about:blank") return true
        val prefix = allowedOriginPrefix
        if (prefix.isNotEmpty() && url.startsWith(prefix)) return true
        return false
    }

    private fun isAllowedResourceUrl(url: String): Boolean {
        if (url == "about:blank") return true
        val prefix = allowedOriginPrefix
        if (prefix.isNotEmpty() && url.startsWith(prefix)) return true

        val parsed = Uri.parse(url)
        val scheme = parsed.scheme?.lowercase() ?: return false
        if (scheme == "data" || scheme == "blob") return true
        if (scheme == "file" || scheme == "content" || scheme == "javascript" || scheme == "intent") {
            return false
        }
        return allowExternalNetwork && (scheme == "https" || scheme == "http")
    }

    private fun blockedResponse(message: String): WebResourceResponse {
        val bytes = message.toByteArray(Charsets.UTF_8)
        return WebResourceResponse(
            "text/plain",
            "utf-8",
            403,
            "Forbidden",
            mapOf("Cache-Control" to "no-store"),
            ByteArrayInputStream(bytes),
        )
    }

    private inner class SandboxJsBridge {
        @JavascriptInterface
        fun postMessage(rawJson: String?) {
            if (rawJson == null || disposed) return
            // Hard cap payload size on native side to protect UI thread & memory.
            if (rawJson.length > 65536) {
                emitEvent(
                    "bridgeRejected",
                    mapOf("reason" to "Message exceeded 64 KB limit"),
                )
                return
            }
            emitEvent("bridgeMessage", mapOf("rawJson" to rawJson))
        }
    }

    private fun emitEvent(type: String, payload: Map<String, Any?>) {
        if (disposed) return
        val event = HashMap<String, Any?>(payload.size + 1)
        event["type"] = type
        event.putAll(payload)
        mainHandler.post {
            if (!disposed) {
                eventSink?.success(event)
            }
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val view = webView
        when (call.method) {
            "loadSandboxUrl" -> {
                if (view == null || disposed) {
                    result.error("DISPOSED", "WebView is disposed", null)
                    return
                }
                val url = call.argument<String>("url")
                val prefix = call.argument<String>("allowedOriginPrefix")
                val allowExt = call.argument<Boolean>("allowExternalNetwork") ?: false
                if (url.isNullOrEmpty() || prefix.isNullOrEmpty() || !url.startsWith(prefix)) {
                    result.error("INVALID_URL", "Sandbox URL must stay within allowed origin prefix", null)
                    return
                }
                allowedOriginPrefix = prefix
                allowExternalNetwork = allowExt
                view.stopLoading()
                view.loadUrl(url)
                result.success(null)
            }

            "evaluateScript" -> {
                if (view == null || disposed) {
                    result.error("DISPOSED", "WebView is disposed", null)
                    return
                }
                val script = call.argument<String>("script") ?: ""
                view.evaluateJavascript(script) { value ->
                    result.success(value)
                }
            }

            "stopLoading" -> {
                view?.stopLoading()
                result.success(null)
            }

            "resetToBlank" -> {
                view?.stopLoading()
                view?.loadUrl("about:blank")
                result.success(null)
            }

            "terminateRenderer" -> {
                if (view == null || disposed) {
                    result.success(false)
                    return
                }
                if (WebViewFeature.isFeatureSupported(WebViewFeature.WEB_VIEW_RENDERER_TERMINATE)) {
                    val terminated = WebViewCompat.getWebViewRenderProcess(view)?.terminate() ?: false
                    result.success(terminated)
                } else {
                    result.success(false)
                }
            }

            "clearSandboxData" -> {
                WebStorage.getInstance().deleteAllData()
                CookieManager.getInstance().removeAllCookies(null)
                CookieManager.getInstance().flush()
                view?.clearCache(true)
                view?.clearHistory()
                result.success(null)
            }

            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
    }

    override fun getView(): View {
        return webView ?: fallbackView
    }

    private fun cleanupWebView() {
        val view = webView ?: return
        webView = null
        try {
            view.stopLoading()
            view.removeJavascriptInterface("__jsLabBridge")
            if (WebViewFeature.isFeatureSupported(WebViewFeature.WEB_VIEW_RENDERER_CLIENT_BASIC_USAGE)) {
                WebViewCompat.setWebViewRenderProcessClient(view, null)
            }
            view.loadUrl("about:blank")
            view.clearHistory()
            view.removeAllViews()
            view.destroy()
        } catch (_: Throwable) {
            // Ignore cleanup exceptions on already-crashed renderer instances.
        }
    }

    override fun dispose() {
        disposed = true
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        eventSink = null
        cleanupWebView()
    }
}
