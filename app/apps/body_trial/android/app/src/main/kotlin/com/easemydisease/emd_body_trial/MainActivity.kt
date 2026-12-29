package com.easemydisease.emd_body_trial

import android.content.Context
import android.os.Build
import android.os.Debug
import android.os.PowerManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Tells the trial which phone it runs on, for the result that the person copies by hand. Nothing is sent. */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "emd/phone").setMethodCallHandler { call, result ->
            if (call.method == "about") result.success(about()) else result.notImplemented()
        }
    }

    private fun about(): Map<String, Any?> {
        val memory = Debug.MemoryInfo().also { Debug.getMemoryInfo(it) }
        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
        return mapOf(
            "name" to "${Build.MANUFACTURER} ${Build.MODEL}",
            "system" to "Android ${Build.VERSION.RELEASE}",
            "memory" to memory.totalPss / 1024,
            "heat" to if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) power.currentThermalStatus else null,
        )
    }
}
