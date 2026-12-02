package com.screentimecompanion.app.usage

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * The Flutter <-> Kotlin boundary for Phase 2. It exposes only the minimum
 * needed to display local usage data. No data leaves the device.
 */
internal class UsageStatsChannel(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val reader = UsageStatsReader(activity)
    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor { runnable ->
        Thread(runnable, "usage-stats-reader").apply { isDaemon = true }
    }
    private val channel = MethodChannel(messenger, CHANNEL_NAME).apply {
        setMethodCallHandler(this@UsageStatsChannel)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            METHOD_HAS_USAGE_ACCESS -> {
                result.success(activity.hasUsageAccessPermission())
            }

            METHOD_OPEN_USAGE_ACCESS_SETTINGS -> {
                result.success(openUsageAccessSettings())
            }

            METHOD_GET_USAGE_REPORT -> {
                val startMillis = call.numberArgument("startMillis")
                val endMillis = call.numberArgument("endMillis")
                if (startMillis == null || endMillis == null) {
                    result.error(
                        ERROR_INVALID_ARGUMENTS,
                        "startMillis and endMillis are required.",
                        null,
                    )
                    return
                }

                if (!activity.hasUsageAccessPermission()) {
                    result.error(
                        ERROR_PERMISSION_DENIED,
                        "Usage access has not been granted.",
                        null,
                    )
                    return
                }

                runInBackground(result) {
                    val snapshot = reader.createSnapshot(startMillis, endMillis)
                    mapOf(
                        "startMillis" to snapshot.startMillis,
                        "endMillis" to snapshot.endMillis,
                        "generatedAtMillis" to snapshot.generatedAtMillis,
                        "totalUsageMillis" to snapshot.totalUsageMillis,
                        "apps" to snapshot.apps.map { app ->
                            mapOf(
                                "packageName" to app.packageName,
                                "appName" to app.appName,
                                "usageMillis" to app.usageMillis,
                                "isSystemApp" to app.isSystemApp,
                            )
                        },
                    )
                }
            }

            METHOD_GET_DAILY_TOTALS -> {
                val days = call.intArgument("days") ?: 7
                if (days !in 1..31) {
                    result.error(
                        ERROR_INVALID_ARGUMENTS,
                        "days must be between 1 and 31.",
                        null,
                    )
                    return
                }

                if (!activity.hasUsageAccessPermission()) {
                    result.error(
                        ERROR_PERMISSION_DENIED,
                        "Usage access has not been granted.",
                        null,
                    )
                    return
                }

                runInBackground(result) {
                    reader.createDailyTotals(days, System.currentTimeMillis()).map { day ->
                        mapOf(
                            "startMillis" to day.startMillis,
                            "endMillis" to day.endMillis,
                            "usageMillis" to day.usageMillis,
                        )
                    }
                }
            }

            else -> result.notImplemented()
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        executor.shutdownNow()
    }

    private fun <T> runInBackground(
        result: MethodChannel.Result,
        block: () -> T,
    ) {
        executor.execute {
            try {
                val value = block()
                mainHandler.post { result.success(value) }
            } catch (error: SecurityException) {
                Log.e(TAG, "Usage access was revoked while reading stats.", error)
                mainHandler.post {
                    result.error(
                        ERROR_PERMISSION_DENIED,
                        "Usage access was revoked. Enable it again in Settings.",
                        null,
                    )
                }
            } catch (error: IllegalArgumentException) {
                Log.e(TAG, "Invalid usage statistics request.", error)
                mainHandler.post {
                    result.error(
                        ERROR_INVALID_ARGUMENTS,
                        error.message ?: "Invalid usage statistics request.",
                        null,
                    )
                }
            } catch (error: Exception) {
                Log.e(TAG, "Failed to read usage statistics.", error)
                mainHandler.post {
                    result.error(
                        ERROR_UNAVAILABLE,
                        "Android could not provide usage statistics right now.",
                        null,
                    )
                }
            }
        }
    }

    private fun openUsageAccessSettings(): Boolean {
        return try {
            activity.startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
            true
        } catch (_: ActivityNotFoundException) {
            try {
                activity.startActivity(Intent(Settings.ACTION_SETTINGS))
                true
            } catch (_: ActivityNotFoundException) {
                false
            }
        }
    }

    private fun MethodCall.numberArgument(name: String): Long? {
        return (arguments as? Map<*, *>)?.get(name)?.let { value ->
            (value as? Number)?.toLong()
        }
    }

    private fun MethodCall.intArgument(name: String): Int? {
        return (arguments as? Map<*, *>)?.get(name)?.let { value ->
            (value as? Number)?.toInt()
        }
    }

    companion object {
        const val CHANNEL_NAME = "com.screentimecompanion.app/usage_stats"

        private const val TAG = "UsageStatsChannel"
        private const val METHOD_HAS_USAGE_ACCESS = "hasUsageAccess"
        private const val METHOD_OPEN_USAGE_ACCESS_SETTINGS = "openUsageAccessSettings"
        private const val METHOD_GET_USAGE_REPORT = "getUsageReport"
        private const val METHOD_GET_DAILY_TOTALS = "getDailyTotals"

        private const val ERROR_INVALID_ARGUMENTS = "INVALID_ARGUMENTS"
        private const val ERROR_PERMISSION_DENIED = "PERMISSION_DENIED"
        private const val ERROR_UNAVAILABLE = "UNAVAILABLE"
    }
}
