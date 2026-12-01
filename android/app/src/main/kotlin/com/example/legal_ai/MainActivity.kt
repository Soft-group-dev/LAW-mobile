package com.example.legal_ai

import android.app.Activity
import android.content.Intent
import android.graphics.pdf.PdfRenderer
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val importRequest = 2101
    private val exportRequest = 2102
    private val maxTextLength = 30_000
    private var pendingResult: MethodChannel.Result? = null
    private var exportText: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "legal_ai/documents")
            .setMethodCallHandler { call, result ->
                if (call.method != "import" && call.method != "export") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                if (pendingResult != null) {
                    result.error("busy", "Fayl oynasi allaqachon ochiq.", null)
                    return@setMethodCallHandler
                }
                pendingResult = result
                try {
                    if (call.method == "import") {
                        val types = if (Build.VERSION.SDK_INT >= 35) {
                            arrayOf("text/plain", "application/pdf")
                        } else {
                            arrayOf("text/plain")
                        }
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = if (types.size == 1) types[0] else "*/*"
                            putExtra(Intent.EXTRA_MIME_TYPES, types)
                        }
                        startActivityForResult(intent, importRequest)
                    } else {
                        exportText = call.argument<String>("text").orEmpty()
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TITLE, call.argument<String>("name") ?: "legal-ai.txt")
                        }
                        startActivityForResult(intent, exportRequest)
                    }
                } catch (_: Exception) {
                    pendingResult = null
                    exportText = null
                    result.error("picker", "Fayl oynasini ochib bo‘lmadi.", null)
                }
            }
    }

    @Deprecated("Receives results from the Android system document picker")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != importRequest && requestCode != exportRequest) return
        val result = pendingResult ?: return
        val content = exportText.orEmpty()
        exportText = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            pendingResult = null
            result.success(null)
            return
        }
        Thread {
            try {
                val value: Any = if (requestCode == importRequest) {
                    readText(uri)
                } else {
                    val output = contentResolver.openOutputStream(uri)
                        ?: error("Document destination unavailable")
                    output.bufferedWriter(Charsets.UTF_8).use { it.write(content) }
                    true
                }
                runOnUiThread {
                    pendingResult = null
                    result.success(value)
                }
            } catch (_: Exception) {
                runOnUiThread {
                    pendingResult = null
                    result.error("file", "Fayl bilan ishlashning imkoni bo‘lmadi.", null)
                }
            }
        }.start()
    }

    private fun readText(uri: Uri): String {
        if (Build.VERSION.SDK_INT >= 35 && contentResolver.getType(uri) == "application/pdf") {
            val descriptor = contentResolver.openFileDescriptor(uri, "r")
                ?: error("PDF unavailable")
            val renderer = try {
                PdfRenderer(descriptor)
            } catch (exception: Exception) {
                descriptor.close()
                throw exception
            }
            renderer.use {
                return buildString {
                    for (index in 0 until it.pageCount) {
                        it.openPage(index).use { page ->
                            for (line in page.textContents) {
                                appendLine(line.text)
                                if (length > maxTextLength) break
                            }
                        }
                        if (length > maxTextLength) break
                    }
                }.take(maxTextLength + 1)
            }
        }
        val stream = contentResolver.openInputStream(uri) ?: error("Text file unavailable")
        return stream.bufferedReader(Charsets.UTF_8).use { reader ->
            buildString {
                val buffer = CharArray(1024)
                while (length <= maxTextLength) {
                    val count = reader.read(buffer, 0, minOf(buffer.size, maxTextLength + 1 - length))
                    if (count < 0) break
                    append(buffer, 0, count)
                }
            }
        }.removePrefix("\uFEFF")
    }
}
