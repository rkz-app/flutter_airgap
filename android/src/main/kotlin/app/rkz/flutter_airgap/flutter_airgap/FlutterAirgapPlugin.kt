package app.rkz.flutter_airgap.flutter_airgap

import android.app.Activity
import android.content.Intent

import io.flutter.embedding.engine.plugins.FlutterPlugin

import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import app.rkz.airgap.sdk.player.QRPlayerActivity
import app.rkz.airgap.sdk.scanner.QRScannerActivity
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.PluginRegistry

class FlutterAirgapPlugin :
    FlutterPlugin,
    MethodCallHandler,
    ActivityAware,
    PluginRegistry.ActivityResultListener { // 1. Implement the interface explicitly

    private lateinit var channel: MethodChannel
    private var activity: Activity? = null
    private var pendingResult: Result? = null // Renamed for clarity

    companion object {
        const val scannerRequestCode = 1223
    }

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "app.rkz.flutter_airgap")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "scan" -> {
                if (pendingResult != null) {
                    result.error("ALREADY_SCANNING", "Scan already in progress", null)
                    return
                }
                this.pendingResult = result
                activity?.let {
                    val intent = Intent(it, QRScannerActivity::class.java)
                    it.startActivityForResult(intent, scannerRequestCode)
                } ?: run {
                    this.pendingResult = null
                    result.error("NO_ACTIVITY", "Activity is null", null)
                }
            }

            "show" -> {
                val dict = call.arguments as? Map<String, Any?>
                if (dict == null) {
                    result.error("INVALID_ARGS", "no dict", null)
                    return
                }

                val dataBase64 = dict["data"] as? String
                if (dataBase64 == null) {
                    result.error("INVALID_DATA", "Data is missing", null)
                    return
                }

                val data: ByteArray = try {
                    android.util.Base64.decode(dataBase64, android.util.Base64.DEFAULT)
                } catch (e: IllegalArgumentException) {
                    result.error("INVALID_DATA", "Data is invalid base64", null)
                    return
                }

                val title = dict["title"] as? String ?: "QR Player"

                activity?.let {
                    val intent = Intent(it, QRPlayerActivity::class.java) // Fixed: use PlayerActivity
                    intent.putExtra("data", data)
                    intent.putExtra("title", title)
                    it.startActivity(intent)
                    result.success(null) // "show" usually doesn't return a result, so reply immediately
                } ?: result.error("NO_ACTIVITY", "Activity is null", null)
            }

            else -> result.notImplemented()
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode == scannerRequestCode) {
            val res = pendingResult
            pendingResult = null // Clear reference immediately to prevent double-replies

            if (res != null) {
                if (resultCode == Activity.RESULT_OK) {
                    val bytes = data?.getByteArrayExtra("data")
                    res.success(bytes)
                } else {
                    res.success(null)
                }
            }
            return true
        }
        return false
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addActivityResultListener(this) // Register self
    }

    override fun onDetachedFromActivity() {
        // Important: we don't have access to the binding here to remove the listener
        // but setting activity to null prevents new calls.
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}