// Stub file for Flutter FFI plugin on Windows.
// The actual Tesseract library (tesseract.dll) is loaded at runtime via dart:ffi.
// No C++ code is needed here since we use pure Dart FFI bindings.

#include <flutter/plugin_registry.h>

namespace tesseract_ocr {

class TesseractOcrPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows* registrar) {
    // No registration needed for FFI plugins
  }

  TesseractOcrPlugin() {}

  virtual ~TesseractOcrPlugin() {}
};

}  // namespace tesseract_ocr
