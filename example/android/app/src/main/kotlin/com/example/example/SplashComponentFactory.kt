package com.example.example

import android.app.Application
import android.os.Build
import android.os.Process
import androidx.annotation.RequiresApi
import androidx.core.app.CoreComponentFactory

/**
 * Runs at the very start of bindApplication (before NetworkSecurityConfigProvider,
 * OEM feature init, makeApplication, and ContentProviders) on API 28+.
 * Spawns the prewarm worker thread early so pthread/ART attach latency overlaps
 * with bindApplication instead of racing SplashActivity.onCreate.
 */
@RequiresApi(Build.VERSION_CODES.P)
class SplashComponentFactory : CoreComponentFactory() {
    override fun instantiateApplication(cl: ClassLoader, className: String): Application {
        try {
            Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_DISPLAY)
        } catch (_: Throwable) {
        }
        SplashPrewarm.startEarly(cl)
        return super.instantiateApplication(cl, className)
    }
}
