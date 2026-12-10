package com.fullphysio.html_clipboard

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.os.PersistableBundle
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class HtmlClipboardPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "html_clipboard")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "write") {
            result.notImplemented()
            return
        }
        val html = call.argument<String>("html")
        val plainText = call.argument<String>("plainText")
        if (html == null || plainText == null) {
            result.error("invalid_arguments", "write needs html and plainText", null)
            return
        }
        val manager = context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager?
        if (manager == null) {
            result.error("no_clipboard", "The system clipboard service is not available", null)
            return
        }
        try {
            val clip = ClipData.newHtmlText("html_clipboard", plainText, html)
            if (call.argument<Boolean>("sensitive") == true) {
                clip.description.extras = PersistableBundle().apply {
                    putBoolean("android.content.extra.IS_SENSITIVE", true)
                }
            }
            manager.setPrimaryClip(clip)
            result.success(null)
        } catch (e: Exception) {
            result.error("write_failed", "Clipboard write failed: ${e.message}", null)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
