## 0.1.0

- Initial release of tesseract_ocr Flutter package.
- Pure Dart FFI bindings for Tesseract OCR C API (capi.h).
- Support for Windows, Linux, and Android platforms.
- High-level `TesseractEngine` API with:
  - Engine initialization (Init1/Init3/Init4)
  - Image input from raw bytes or file paths
  - Text recognition with confidence scores
  - Result iterator for word-level bounding boxes
  - HOCR output support
  - Variable get/set
  - Page segmentation mode control
- `TessdataManager` for managing language data on mobile.
- `OcrResult` with structured output (words, lines, paragraphs).
- Complete C API coverage via `TesseractBindings` low-level class.
- Example app with image picker and OCR processing UI.
