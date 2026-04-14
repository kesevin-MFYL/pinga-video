package com.bxrhhy.pinga_video

import android.app.Application
import io.flutter.embedding.engine.FlutterEngine
import com.banuba.sdk.utils.ContextProvider

class MyApplication : Application() {
    private var flutterEngine: FlutterEngine? = null

    override fun onCreate() {
        super.onCreate()
        ContextProvider.setContext(this)
    }

    fun getFlutterEngine(): FlutterEngine {
        return flutterEngine ?: FlutterEngine(this).also { flutterEngine = it }
    }

    fun destroyFlutterEngine() {
        flutterEngine?.destroy()
        flutterEngine = null
    }
}