package com.example.healthify

import android.content.Intent
import android.util.Log
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Health Connect's permission flow uses registerForActivityResult, which needs a
// FragmentActivity. Default is FlutterActivity; this swaps it for the fragment variant.
class MainActivity : FlutterFragmentActivity() {
    private val channelName = "healthify/health_connect"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openHealthConnectSettings" -> result.success(openHealthConnectSettings())
                    else -> result.notImplemented()
                }
            }
    }

    // Sends the user to Health Connect to grant access manually (used once HC has
    // locked its in-app dialog). The per-app page (MANAGE_HEALTH_PERMISSIONS) is
    // most direct but is guarded for third-party callers on some versions (throws
    // SecurityException, e.g. Android 17), so we fall through to HEALTH_HOME_SETTINGS,
    // then the legacy actions, then the standalone HC app.
    private fun openHealthConnectSettings(): Boolean {
        val candidates = listOf(
            Intent("android.health.connect.action.MANAGE_HEALTH_PERMISSIONS")
                .putExtra(Intent.EXTRA_PACKAGE_NAME, packageName),
            Intent("android.health.connect.action.HEALTH_HOME_SETTINGS"),
            Intent("androidx.health.connect.action.MANAGE_HEALTH_PERMISSIONS")
                .putExtra(Intent.EXTRA_PACKAGE_NAME, packageName),
            Intent("androidx.health.connect.action.HEALTH_CONNECT_SETTINGS"),
        )
        for (intent in candidates) {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            try {
                startActivity(intent)
                Log.i("FLUTTER_HEALTH", "Opened Health Connect via ${intent.action}")
                return true
            } catch (e: Exception) {
                // Action missing (ActivityNotFound) or guarded for third-party
                // callers (SecurityException) — try the next candidate.
                Log.i("FLUTTER_HEALTH", "Can't start ${intent.action}: ${e.javaClass.simpleName}")
            }
        }
        // Android 13 and below: open the standalone Health Connect app itself.
        packageManager.getLaunchIntentForPackage("com.google.android.apps.healthdata")
            ?.let {
                it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(it)
                Log.i("FLUTTER_HEALTH", "Launched Health Connect app directly")
                return true
            }
        Log.w("FLUTTER_HEALTH", "Could not open Health Connect on this device")
        return false
    }
}
