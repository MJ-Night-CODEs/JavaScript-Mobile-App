package com.jslab.firstprinciples.js_first_principles_dom_lab.backup

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

/**
 * Saves and opens backup files through Android's own file dialogs, so the
 * learner chooses the place (Downloads, Drive, a USB stick) and the app needs
 * no storage permission.
 */
class BackupFilesPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener {

    private lateinit var channel: MethodChannel
    private var binding: ActivityPluginBinding? = null
    private var pending: MethodChannel.Result? = null
    private var pendingText: String? = null
    private val main = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(flutter: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutter.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(flutter: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(b: ActivityPluginBinding) {
        binding = b
        b.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        binding?.removeActivityResultListener(this)
        binding = null
    }

    override fun onReattachedToActivityForConfigChanges(b: ActivityPluginBinding) =
        onAttachedToActivity(b)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val activity = binding?.activity
        if (activity == null) {
            result.error("no_activity", "The app is not on screen.", null)
            return
        }
        if (pending != null) {
            result.error("busy", "A file dialog is already open.", null)
            return
        }
        when (call.method) {
            "save" -> {
                val name = call.argument<String>("name") ?: "backup.json"
                pendingText = call.argument<String>("text") ?: ""
                pending = result
                val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = "application/json"
                    putExtra(Intent.EXTRA_TITLE, name)
                }
                activity.startActivityForResult(intent, SAVE)
            }
            "open" -> {
                pending = result
                val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    // Drive and some file apps do not label .json files.
                    type = "*/*"
                    putExtra(
                        Intent.EXTRA_MIME_TYPES,
                        arrayOf("application/json", "text/plain", "application/octet-stream"),
                    )
                }
                activity.startActivityForResult(intent, OPEN)
            }
            else -> result.notImplemented()
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != SAVE && requestCode != OPEN) return false
        val result = pending ?: return true
        val text = pendingText
        pending = null
        pendingText = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(if (requestCode == SAVE) false else null)
            return true
        }
        val resolver = binding?.activity?.contentResolver
        if (resolver == null) {
            result.error("no_activity", "The app is not on screen.", null)
            return true
        }
        // File work off the main thread, the answer back on it.
        Thread {
            try {
                if (requestCode == SAVE) {
                    write(resolver, uri, text ?: "")
                    main.post { result.success(true) }
                } else {
                    val read = read(resolver, uri)
                    main.post { result.success(read) }
                }
            } catch (e: Exception) {
                main.post { result.error("io", e.message ?: "File error", null) }
            }
        }.start()
        return true
    }

    private fun write(resolver: android.content.ContentResolver, uri: Uri, text: String) {
        resolver.openOutputStream(uri, "wt")?.use { it.write(text.toByteArray(Charsets.UTF_8)) }
            ?: throw IllegalStateException("The file could not be written.")
    }

    private fun read(resolver: android.content.ContentResolver, uri: Uri): String {
        val stream = resolver.openInputStream(uri)
            ?: throw IllegalStateException("The file could not be opened.")
        stream.use {
            val bytes = it.readBytes()
            if (bytes.size > MAX_BYTES) throw IllegalStateException("The file is too large to be a backup.")
            return String(bytes, Charsets.UTF_8)
        }
    }

    companion object {
        const val CHANNEL = "jslab/backup_files"
        private const val SAVE = 4801
        private const val OPEN = 4802
        private const val MAX_BYTES = 50 * 1024 * 1024
    }
}
