// Stub file for Flutter FFI plugin on Linux.
// The actual Tesseract library (libtesseract.so) is loaded at runtime via dart:ffi.

#include <flutter/plugin_registry.h>

namespace tesseract_ocr {

class TesseractOcrPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarGtk* registrar) {
    // No registration needed for FFI plugins
  }

  TesseractOcrPlugin() {}

  virtual ~TesseractOcrPlugin() {}
};

}  // namespace tesseract_ocr
