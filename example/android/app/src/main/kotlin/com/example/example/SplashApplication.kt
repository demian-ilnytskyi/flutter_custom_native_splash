package com.example.example

import android.app.Application
import android.content.Context
import android.os.Process

class SplashApplication : Application() {
    override fun attachBaseContext(base: Context) {
        try {
            Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_DISPLAY)
        } catch (_: Throwable) {
        }
        super.attachBaseContext(base)
        SplashPrewarm.provideContext(this)
    }
}
