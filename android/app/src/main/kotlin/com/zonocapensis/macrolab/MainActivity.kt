package com.zonocapensis.macrolab

import android.content.Context
import android.content.Intent
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

class MainActivity : FlutterFragmentActivity() {
    companion object {
        const val WEAR_CHANNEL = "com.zonocapensis.macrolab/wear_os"
        const val WEAR_PREFS = "macrolab_wear_os_bridge"
        const val WEAR_SUMMARY_KEY = "daily_summary_json"
        const val WEAR_SUMMARY_PATH = "/macrolab/daily_summary"
        const val WEAR_QUICK_ACTION_PATH = "/macrolab/quick_action"
        const val ACTION_WEAR_SUMMARY_UPDATED = "com.zonocapensis.macrolab.WEAR_SUMMARY_UPDATED"
    }

    private var wearChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        wearChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WEAR_CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "syncDailySummary" -> {
                        val args = call.arguments as? Map<*, *>
                        if (args == null) {
                            result.error("INVALID_ARGS", "Expected summary map", null)
                            return@setMethodCallHandler
                        }
                        val json = JSONObject()
                        args.forEach { (k, v) ->
                            if (k is String && v != null) {
                                json.put(k, v)
                            }
                        }
                        getSharedPreferences(WEAR_PREFS, Context.MODE_PRIVATE)
                            .edit()
                            .putString(WEAR_SUMMARY_KEY, json.toString())
                            .apply()

                        // Broadcast locally so a WearableListenerService / DataClient
                        // companion module can relay /macrolab/daily_summary to Wear OS.
                        sendBroadcast(
                            Intent(ACTION_WEAR_SUMMARY_UPDATED).apply {
                                setPackage(packageName)
                                putExtra("data_path", WEAR_SUMMARY_PATH)
                                putExtra("payload_json", json.toString())
                            },
                        )
                        result.success(true)
                    }

                    "getBridgeStatus" -> {
                        result.success(
                            mapOf(
                                "available" to true,
                                "channel" to WEAR_CHANNEL,
                                "summaryDataPath" to WEAR_SUMMARY_PATH,
                                "quickActionMessagePath" to WEAR_QUICK_ACTION_PATH,
                            ),
                        )
                    }

                    else -> result.notImplemented()
                }
            }
        }
    }

    /**
     * Dispatches an incoming Wear OS watch action (`/macrolab/quick_action`)
     * into the active Flutter engine so MacroLab logs water or quick calories.
     */
    fun dispatchWearAction(payload: Map<String, Any>) {
        runOnUiThread {
            wearChannel?.invokeMethod("onWearAction", payload)
        }
    }
}
