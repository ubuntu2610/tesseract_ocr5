package com.example.tesseract_ocr

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.PluginRegistry

/**
 * Tesseract OCR FFI Plugin for Android.
 *
 * This plugin ensures that the native Tesseract library is loaded
 * before Dart code attempts to use it via dart:ffi.
 */
class TesseractOcrPlugin {
    companion object {
        private var initialized = false

        fun registerWith(registrar: PluginRegistry.Registrar) {
            ensureInitialized()
        }

        fun registerWith(engine: FlutterEngine) {
            ensureInitialized()
        }

        private fun ensureInitialized() {
            if (initialized) return
            try {
                System.loadLibrary("tesseract")
                initialized = true
            } catch (e: UnsatisfiedLinkError) {
                // The library may not be bundled; Dart side will handle the error
            }
        }
    }
}
