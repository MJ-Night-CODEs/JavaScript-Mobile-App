package com.jslab.firstprinciples.js_first_principles_dom_lab

import com.jslab.firstprinciples.js_first_principles_dom_lab.backup.BackupFilesPlugin
import com.jslab.firstprinciples.js_first_principles_dom_lab.sandbox.SandboxWebViewPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(SandboxWebViewPlugin())
        flutterEngine.plugins.add(BackupFilesPlugin())
    }
}
