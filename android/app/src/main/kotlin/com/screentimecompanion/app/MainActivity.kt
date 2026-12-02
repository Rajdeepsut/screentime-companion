package com.screentimecompanion.app

import com.screentimecompanion.app.usage.UsageStatsChannel
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var usageStatsChannel: UsageStatsChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        usageStatsChannel = UsageStatsChannel(
            activity = this,
            messenger = flutterEngine.dartExecutor.binaryMessenger,
        )
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        usageStatsChannel?.dispose()
        usageStatsChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
