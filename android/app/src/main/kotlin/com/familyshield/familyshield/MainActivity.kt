package com.familyshield.familyshield

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Handles explicit Android ACTION_SEND (text/plain) share intents strictly in memory.
 * Never persists shared messages to disk or reads private SMS/WhatsApp storage.
 */
class MainActivity : FlutterActivity() {
    private val shareChannelName = "com.familyshield.app/share"
    private var shareChannel: MethodChannel? = null
    private var pendingSharedText: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        pendingSharedText = extractSharedText(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, shareChannelName)
        shareChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialSharedText" -> {
                    val value = pendingSharedText
                    pendingSharedText = null
                    result.success(value)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val text = extractSharedText(intent) ?: return
        shareChannel?.invokeMethod("onSharedText", text)
    }

    private fun extractSharedText(intent: Intent?): String? {
        if (intent == null || intent.action != Intent.ACTION_SEND) return null
        if (intent.type != "text/plain") return null
        val shared = intent.getStringExtra(Intent.EXTRA_TEXT)?.trim() ?: return null
        if (shared.isEmpty()) return null
        // Cap length defensively to protect UI and memory from oversized payloads.
        return shared.take(4000)
    }
}
