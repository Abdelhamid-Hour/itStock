package com.example.itstock_app

import android.app.Activity
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    private val createPdf = 401
    private var pending: Pair<ByteArray, MethodChannel.Result>? = null

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "itstock/pdf")
            .setMethodCallHandler { call, result ->
                if (call.method != "save") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val bytes = call.argument<ByteArray>("bytes")
                if (bytes == null || pending != null) {
                    result.error("invalid", "Export indisponible", null)
                    return@setMethodCallHandler
                }
                pending = bytes to result
                val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = "application/pdf"
                    putExtra(Intent.EXTRA_TITLE, call.argument<String>("name"))
                }
                try {
                    startActivityForResult(intent, createPdf)
                } catch (e: Exception) {
                    pending = null
                    result.error("picker", "Sélecteur indisponible", null)
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != createPdf) return
        val (bytes, result) = pending ?: return
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(false)
            return
        }
        thread {
            val saved = runCatching {
                checkNotNull(contentResolver.openOutputStream(uri)).use { it.write(bytes) }
            }
            runOnUiThread {
                if (saved.isSuccess) result.success(true)
                else result.error("write", "Écriture impossible", null)
            }
        }
    }
}
