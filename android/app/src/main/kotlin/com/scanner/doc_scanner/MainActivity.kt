package com.scanner.doc_scanner

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {

    private val channelName = "com.scanner.doc_scanner/heic"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "convertHeicToJpeg" -> {
                    val inputPath = call.argument<String>("path")

                    if (inputPath.isNullOrBlank()) {
                        result.error(
                            "INVALID_PATH",
                            "HEIC file path is empty",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    try {
                        val bitmap = decodeImage(inputPath)

                        val outputFile = File(
                            cacheDir,
                            "heic_${System.currentTimeMillis()}.jpg"
                        )

                        FileOutputStream(outputFile).use { stream ->
                            bitmap.compress(
                                Bitmap.CompressFormat.JPEG,
                                95,
                                stream
                            )
                        }

                        bitmap.recycle()

                        result.success(outputFile.absolutePath)

                    } catch (e: Exception) {
                        result.error(
                            "HEIC_CONVERSION_FAILED",
                            e.message,
                            null
                        )
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun decodeImage(path: String): Bitmap {
        val file = File(path)

        if (!file.exists()) {
            throw IllegalArgumentException(
                "Input file does not exist"
            )
        }

        return if (Build.VERSION.SDK_INT >= 28) {
            val source = ImageDecoder.createSource(file)

            ImageDecoder.decodeBitmap(source) { decoder, _, _ ->
                decoder.allocator =
                    ImageDecoder.ALLOCATOR_SOFTWARE
            }
        } else {
            BitmapFactory.decodeFile(path)
                ?: throw IllegalStateException(
                    "Cannot decode image"
                )
        }
    }
}
