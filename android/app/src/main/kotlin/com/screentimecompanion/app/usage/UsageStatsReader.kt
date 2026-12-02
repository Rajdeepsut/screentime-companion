package com.screentimecompanion.app.usage

import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Build
import java.util.Calendar

internal data class AppUsageRecord(
    val packageName: String,
    val appName: String,
    val usageMillis: Long,
    val isSystemApp: Boolean,
)

internal data class UsageSnapshot(
    val startMillis: Long,
    val endMillis: Long,
    val generatedAtMillis: Long,
    val totalUsageMillis: Long,
    val apps: List<AppUsageRecord>,
)

internal data class DailyUsageRecord(
    val startMillis: Long,
    val endMillis: Long,
    val usageMillis: Long,
)

/**
 * Reads app-level foreground usage from Android's UsageStatsManager.
 *
 * This deliberately reports "foreground app usage", not exact physical
 * screen-on time. Android usage statistics are approximate, can be delayed,
 * and aggregate apps that were visible at the same time.
 */
internal class UsageStatsReader(context: Context) {
    private val appContext = context.applicationContext
    private val usageStatsManager =
        appContext.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
    private val packageManager: PackageManager = appContext.packageManager
    private val labelCache = mutableMapOf<String, ResolvedApp>()

    fun createSnapshot(startMillis: Long, endMillis: Long): UsageSnapshot {
        require(startMillis >= 0) { "startMillis must be positive" }
        require(endMillis > startMillis) { "endMillis must be after startMillis" }
        require(endMillis - startMillis <= MAX_RANGE_MILLIS) {
            "The requested range is too large"
        }

        val totalsByPackage = queryTotalsByPackage(startMillis, endMillis)

        val apps = totalsByPackage.mapNotNull { (packageName, totalMillis) ->
            if (packageName.isBlank() || totalMillis <= 0L) {
                return@mapNotNull null
            }

            val resolved = resolveApp(packageName)
            AppUsageRecord(
                packageName = packageName,
                appName = resolved.label,
                usageMillis = totalMillis.coerceAtMost(endMillis - startMillis),
                isSystemApp = resolved.isSystemApp,
            )
        }.sortedWith(
            compareByDescending<AppUsageRecord> { it.usageMillis }
                .thenBy { it.appName.lowercase() },
        )

        return UsageSnapshot(
            startMillis = startMillis,
            endMillis = endMillis,
            generatedAtMillis = System.currentTimeMillis(),
            totalUsageMillis = apps.sumOf { it.usageMillis },
            apps = apps,
        )
    }

    /**
     * Returns one total per local calendar day, oldest first. This powers the
     * seven-day chart without asking the UI layer to know about Android APIs.
     */
    fun createDailyTotals(days: Int, endMillis: Long): List<DailyUsageRecord> {
        require(days in 1..31) { "days must be between 1 and 31" }

        val dayStarts = buildList {
            val cursor = Calendar.getInstance().apply {
                timeInMillis = endMillis
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }

            repeat(days) {
                add(cursor.timeInMillis)
                cursor.add(Calendar.DAY_OF_YEAR, -1)
                cursor.set(Calendar.HOUR_OF_DAY, 0)
                cursor.set(Calendar.MINUTE, 0)
                cursor.set(Calendar.SECOND, 0)
                cursor.set(Calendar.MILLISECOND, 0)
            }
        }.reversed()

        return dayStarts.mapIndexed { index, startMillis ->
            val dayEndMillis = if (index == dayStarts.lastIndex) {
                endMillis
            } else {
                dayStarts[index + 1]
            }

            val usageMillis = if (dayEndMillis > startMillis) {
                queryTotalsByPackage(startMillis, dayEndMillis).values.sum()
            } else {
                0L
            }

            DailyUsageRecord(
                startMillis = startMillis,
                endMillis = dayEndMillis,
                usageMillis = usageMillis,
            )
        }
    }

    /**
     * UsageStatsManager returns interval buckets. Summing the buckets for each
     * package gives the best available per-app total for this window. Android
     * does not expose an exact screen-on ledger to third-party apps.
     */
    private fun queryTotalsByPackage(
        startMillis: Long,
        endMillis: Long,
    ): Map<String, Long> {
        val stats = usageStatsManager.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            startMillis,
            endMillis,
        ) ?: return emptyMap()

        val totals = mutableMapOf<String, Long>()
        for (stat in stats) {
            val packageName = stat.packageName ?: continue
            val foregroundMillis = stat.totalTimeInForeground
            if (foregroundMillis <= 0L) continue

            totals[packageName] = (totals[packageName] ?: 0L) + foregroundMillis
        }
        return totals
    }

    private fun resolveApp(packageName: String): ResolvedApp {
        labelCache[packageName]?.let { return it }

        val info = getApplicationInfo(packageName)
        val resolved = if (info != null) {
            val label = runCatching {
                packageManager.getApplicationLabel(info).toString()
            }.getOrNull()?.takeIf { it.isNotBlank() } ?: fallbackLabel(packageName)

            ResolvedApp(
                label = label,
                isSystemApp = info.flags and ApplicationInfo.FLAG_SYSTEM != 0,
            )
        } else {
            ResolvedApp(
                label = fallbackLabel(packageName),
                isSystemApp = false,
            )
        }

        labelCache[packageName] = resolved
        return resolved
    }

    private fun getApplicationInfo(packageName: String): ApplicationInfo? {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getApplicationInfo(
                    packageName,
                    PackageManager.ApplicationInfoFlags.of(0L),
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.getApplicationInfo(packageName, 0)
            }
        } catch (_: PackageManager.NameNotFoundException) {
            null
        }
    }

    private fun fallbackLabel(packageName: String): String {
        return packageName
            .substringAfterLast('.')
            .replace('_', ' ')
            .replaceFirstChar { character ->
                if (character.isLowerCase()) character.titlecase() else character.toString()
            }
    }

    private data class ResolvedApp(
        val label: String,
        val isSystemApp: Boolean,
    )

    private companion object {
        const val MAX_RANGE_MILLIS = 366L * 24L * 60L * 60L * 1000L
    }
}
