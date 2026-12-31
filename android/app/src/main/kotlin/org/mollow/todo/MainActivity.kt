package org.mollow.todo

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // The other end is in lib/storage_io.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "todo/widget")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "directory" -> result.success(filesDir.path)
                    "refresh" -> {
                        TodoWidget.refreshAll(this)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
