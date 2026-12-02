package com.screentimecompanion.app.usage

import android.app.AppOpsManager
import android.content.Context
import android.os.Build
import android.os.Process

/**
 * Android's Usage Access permission is an app-op rather than a normal runtime
 * permission, so it cannot be requested with requestPermissions(). This checks
 * the app-op directly and the UI opens Settings for the user to grant it.
 */
internal fun Context.hasUsageAccessPermission(): Boolean {
    val appOps = getSystemService(Context.APP_OPS_SERVICE) as? AppOpsManager
        ?: return false

    val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        appOps.unsafeCheckOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            packageName,
        )
    } else {
        @Suppress("DEPRECATION")
        appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            packageName,
        )
    }

    return mode == AppOpsManager.MODE_ALLOWED
}
