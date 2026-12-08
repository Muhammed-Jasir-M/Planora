package com.example.planora

import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private val channelName = "com.example.planora/launcher"
    private var launcherChannel: MethodChannel? = null
    private var pendingAction: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingAction = intent?.getStringExtra("planora_action")

        launcherChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialAction" -> {
                        val action = pendingAction
                        pendingAction = null
                        result.success(action)
                    }
                    "updateTodayWidget" -> {
                        val payload = call.argument<String>("payload") ?: "{}"
                        PlanoraTodayWidgetProvider.saveAndRefresh(applicationContext, payload)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val action = intent.getStringExtra("planora_action")
        if (!action.isNullOrBlank()) {
            launcherChannel?.invokeMethod("onLauncherAction", action)
        }
    }
}
