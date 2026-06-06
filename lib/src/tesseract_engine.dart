import 'dart:ffi';
import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

import 'bindings/tesseract_bindings.dart';
import 'enums.dart';
import 'ocr_result.dart';

/// High-level Dart wrapper for Tesseract OCR via dart:ffi.
///
/// Usage:
/// ```dart
/// final engine = TesseractEngine();
/// await engine.init(language: 'eng', dataPath: '/path/to/tessdata');
/// final result = engine.performOcr(imageBytes: bytes, width: 800, height: 600);
/// print(result.text);
/// engine.dispose();
/// ```
class TesseractEngine {
  TesseractEngine() {
    _lib = loadTesseractLibrary();
    _bindings = TesseractBindings(_lib);
    _handle = _bindings.TessBaseAPICreate();
    if (_handle == nullptr) {
      throw StateError('Failed to create TesseractBaseAPI instance');
    }
  }

  late final DynamicLibrary _lib;
  late final TesseractBindings _bindings;
  late final TessBaseAPIPtr _handle;
  bool _initialized = false;
  bool _disposed = false;

  /// Whether the engine has been initialized.
  bool get isInitialized => _initialized;

  /// Whether the engine has been disposed.
  bool get isDisposed => _disposed;

  /// Get the Tesseract version string.
  String get version {
    final ptr = _bindings.TessVersion();
    final version = ptr.toDartString();
    return version;
  }

  /// Initialize the Tesseract engine.
  ///
  /// [dataPath] - Path to the tessdata directory. If null, uses the
  ///   TESSDATA_PREFIX environment variable or platform default.
  /// [language] - Language(s) to use, e.g. 'eng', 'chi_sim', 'eng+chi_sim'.
  /// [mode] - OCR engine mode. Defaults to [TessOcrEngineMode.oemDefault].
  /// [configs] - Optional list of config file paths.
  /// [variables] - Optional map of variable name/value pairs to set.
  Future<void> init({
    String? dataPath,
    String language = 'eng',
    TessOcrEngineMode mode = TessOcrEngineMode.oemDefault,
    List<String>? configs,
    Map<String, String>? variables,
  }) async {
    _checkNotDisposed();

    if (_initialized) {
      throw StateError('Engine already initialized. Call end() first or create a new instance.');
    }

    final dataPathPtr = dataPath != null ? dataPath.toNativeUtf8() : nullptr;
    final langPtr = language.toNativeUtf8();

    try {
      int rc;
      if (configs != null && configs.isNotEmpty) {
        // Init1 with configs
        final configPtrs = <Pointer<Utf8>>[];
        for (final cfg in configs) {
          configPtrs.add(cfg.toNativeUtf8());
        }
        final configArray = malloc<Pointer<Utf8>>(configPtrs.length);
        for (var i = 0; i < configPtrs.length; i++) {
          configArray[i] = configPtrs[i];
        }
        rc = _bindings.TessBaseAPIInit1(
          _handle,
          dataPathPtr ?? nullptr,
          langPtr,
          mode.value,
          configArray,
          configPtrs.length,
        );
        for (final p in configPtrs) {
          malloc.free(p);
        }
        malloc.free(configArray);
      } else {
        // Init3 - simplest initialization
        rc = _bindings.TessBaseAPIInit3(
          _handle,
          dataPathPtr ?? nullptr,
          langPtr,
        );
      }

      if (rc != 0) {
        throw StateError('Tesseract init failed with error code $rc. '
            'Make sure tessdata is available at: ${dataPath ?? "TESSDATA_PREFIX env var"}');
      }

      // Set variables
      if (variables != null) {
        for (final entry in variables.entries) {
          setVariable(entry.key, entry.value);
        }
      }

      _initialized = true;
    } finally {
      if (dataPathPtr != nullptr) malloc.free(dataPathPtr);
      malloc.free(langPtr);
    }
  }

  /// Initialize with inline training data (Init5).
  ///
  /// [data] - The raw traineddata file bytes.
  /// [language] - Language name for this data.
  /// [mode] - OCR engine mode.
  Future<void> initWithData({
    required Uint8List data,
    String language = 'eng',
    TessOcrEngineMode mode = TessOcrEngineMode.oemLstmOnly,
  }) async {
    _checkNotDisposed();
    if (_initialized) {
      throw StateError('Engine already initialized.');
    }

    final dataPtr = malloc<Uint8>(data.length);
    final dataList = dataPtr.asTypedList(data.length);
    dataList.setAll(0, data);
    final langPtr = language.toNativeUtf8();

    try {
      final rc = _bindings.TessBaseAPIInit4(
        _handle,
        nullptr, // datapath
        langPtr,
        mode.value,
        nullptr, // configs
        0, // configs_size
        nullptr, // vars_vec
        nullptr, // vars_values
        0, // vars_vec_size
        0, // set_only_non_debug_params
      );

      if (rc != 0) {
        throw StateError('Tesseract initWithData failed with error code $rc');
      }
      _initialized = true;
    } finally {
      malloc.free(dataPtr);
      malloc.free(langPtr);
    }
  }

  /// End the current recognition but keep the engine alive for re-initialization.
  void end() {
    _checkNotDisposed();
    if (_initialized) {
      _bindings.TessBaseAPIEnd(_handle);
      _initialized = false;
    }
  }

  /// Set a Tesseract variable.
  bool setVariable(String name, String value) {
    _checkNotDisposed();
    final namePtr = name.toNativeUtf8();
    final valuePtr = value.toNativeUtf8();
    try {
      return _bindings.TessBaseAPISetVariable(_handle, namePtr, valuePtr) != 0;
    } finally {
      malloc.free(namePtr);
      malloc.free(valuePtr);
    }
  }

  /// Get a Tesseract string variable.
  String? getStringVariable(String name) {
    _checkNotDisposed();
    final namePtr = name.toNativeUtf8();
    try {
      final ptr = _bindings.TessBaseAPIGetStringVariable(_handle, namePtr);
      if (ptr == nullptr) return null;
      return ptr.toDartString();
    } finally {
      malloc.free(namePtr);
    }
  }

  /// Set the page segmentation mode.
  void setPageSegMode(TessPageSegMode mode) {
    _checkNotDisposed();
    _bindings.TessBaseAPISetPageSegMode(_handle, mode.value);
  }

  /// Get the current page segmentation mode.
  TessPageSegMode getPageSegMode() {
    _checkNotDisposed();
    final val = _bindings.TessBaseAPIGetPageSegMode(_handle);
    return TessPageSegMode.fromValue(val);
  }

  /// Set the image from raw byte data (e.g., RGBA, RGB, or grayscale).
  ///
  /// [imageBytes] - Raw pixel data.
  /// [width] - Image width in pixels.
  /// [height] - Image height in pixels.
  /// [bytesPerPixel] - Number of bytes per pixel (1=grayscale, 3=RGB, 4=RGBA).
  void setImageFromBytes({
    required Uint8List imageBytes,
    required int width,
    required int height,
    int bytesPerPixel = 4,
  }) {
    _checkNotInitialized();
    final ptr = malloc<Uint8>(imageBytes.length);
    final list = ptr.asTypedList(imageBytes.length);
    list.setAll(0, imageBytes);
    try {
      _bindings.TessBaseAPISetImage(
        _handle,
        ptr,
        width,
        height,
        bytesPerPixel,
        width * bytesPerPixel,
      );
    } finally {
      malloc.free(ptr);
    }
  }

  /// Set the image from a file path (uses Tesseract's built-in image loading via Leptonica).
  bool processPagesToFile({
    required String inputPath,
    String? retryConfig,
    int timeoutMillisec = 0,
  }) {
    _checkNotInitialized();
    final pathPtr = inputPath.toNativeUtf8();
    final retryPtr = retryConfig?.toNativeUtf8() ?? nullptr;
    try {
      return _bindings.TessBaseAPIProcessPages(
            _handle,
            pathPtr,
            retryPtr,
            timeoutMillisec,
            nullptr,
          ) !=
          0;
    } finally {
      malloc.free(pathPtr);
      if (retryPtr != nullptr) malloc.free(retryPtr);
    }
  }

  /// Perform OCR on the currently set image.
  ///
  /// Call [setImageFromBytes] or [processPagesToFile] first to set the image.
  /// Returns the full OCR result with text, confidence, and structured data.
  OcrResult performOcr({
    bool includeHocr = false,
  }) {
    _checkNotInitialized();

    // Recognize
    final rc = _bindings.TessBaseAPIRecognize(_handle, nullptr);
    if (rc != 0) {
      throw StateError('OCR recognition failed with error code $rc');
    }

    // Get UTF-8 text
    final textPtr = _bindings.TessBaseAPIGetUTF8Text(_handle);
    final text = textPtr != nullptr ? textPtr.toDartString() : '';
    if (textPtr != nullptr) _bindings.TessDeleteText(textPtr);

    // Get mean confidence
    final meanConf = _bindings.TessBaseAPIMeanTextConf(_handle);

    // Get word confidences
    final wordConfPtr = _bindings.TessBaseAPIAllWordConfidences(_handle);
    final wordConfidences = <int>[];
    if (wordConfPtr != nullptr) {
      var i = 0;
      while (wordConfPtr[i] != 0) {
        wordConfidences.add(wordConfPtr[i]);
        i++;
      }
      _bindings.TessDeleteIntArray(wordConfPtr);
    }

    // Get HOCR if requested
    String? hocr;
    if (includeHocr) {
      final hocrPtr = _bindings.TessBaseAPIGetHOCRText(_handle, 0);
      if (hocrPtr != nullptr) {
        hocr = hocrPtr.toDartString();
        _bindings.TessDeleteText(hocrPtr);
      }
    }

    // Extract structured results using the result iterator
    final words = <OcrWord>[];
    final lines = <OcrLine>[];
    final paragraphs = <OcrParagraph>[];

    final iter = _bindings.TessBaseAPIGetIterator(_handle);
    if (iter != nullptr) {
      try {
        // Extract words
        var hasMore = true;
        while (hasMore) {
          final wordTextPtr = _bindings.TessResultIteratorGetUTF8Text(
            iter,
            TessPageIteratorLevel.rilWord.value,
          );
          if (wordTextPtr == nullptr) break;

          final wordText = wordTextPtr.toDartString();
          _bindings.TessDeleteText(wordTextPtr);

          final confidence = _bindings.TessResultIteratorConfidence(
            iter,
            TessPageIteratorLevel.rilWord.value,
          );

          // Get bounding box
          final leftPtr = malloc<Int32>();
          final topPtr = malloc<Int32>();
          final rightPtr = malloc<Int32>();
          final bottomPtr = malloc<Int32>();

          try {
            final pageIter = _bindings.TessResultIteratorGetPageIterator(iter);
            final hasBox = _bindings.TessPageIteratorBoundingBox(
              pageIter,
              TessPageIteratorLevel.rilWord.value,
              leftPtr,
              topPtr,
              rightPtr,
              bottomPtr,
            );

            words.add(OcrWord(
              text: wordText,
              left: hasBox != 0 ? leftPtr.value : 0,
              top: hasBox != 0 ? topPtr.value : 0,
              right: hasBox != 0 ? rightPtr.value : 0,
              bottom: hasBox != 0 ? bottomPtr.value : 0,
              confidence: confidence,
            ));
          } finally {
            malloc.free(leftPtr);
            malloc.free(topPtr);
            malloc.free(rightPtr);
            malloc.free(bottomPtr);
          }

          hasMore = _bindings.TessResultIteratorNext(
            iter,
            TessPageIteratorLevel.rilWord.value,
          ) !=
          0;
        }
      } finally {
        _bindings.TessResultIteratorDelete(iter);
      }
    }

    return OcrResult(
      text: text,
      meanConfidence: meanConf,
      wordConfidences: wordConfidences,
      words: words,
      lines: lines,
      paragraphs: paragraphs,
      hocr: hocr,
      pageSegMode: getPageSegMode(),
      engineMode: TessOcrEngineMode.oemDefault,
      language: getInitLanguagesAsString(),
    );
  }

  /// Convenience method: perform OCR on raw image bytes.
  ///
  /// This combines [setImageFromBytes] and [performOcr] into a single call.
  OcrResult ocrFromBytes({
    required Uint8List imageBytes,
    required int width,
    required int height,
    int bytesPerPixel = 4,
    bool includeHocr = false,
  }) {
    setImageFromBytes(
      imageBytes: imageBytes,
      width: width,
      height: height,
      bytesPerPixel: bytesPerPixel,
    );
    return performOcr(includeHocr: includeHocr);
  }

  /// Convenience method: perform OCR on an image file.
  OcrResult ocrFromFile(String path, {bool includeHocr = false}) {
    _checkNotInitialized();
    final pathPtr = path.toNativeUtf8();
    try {
      final rc = _bindings.TessBaseAPIProcessPages(_handle, pathPtr, nullptr, 0, nullptr);
      if (rc == 0) {
        throw StateError('Failed to process image file: $path');
      }
    } finally {
      malloc.free(pathPtr);
    }
    return performOcr(includeHocr: includeHocr);
  }

  /// Get the initialized languages as a string.
  String getInitLanguagesAsString() {
    _checkNotDisposed();
    final ptr = _bindings.TessBaseAPIGetInitLanguagesAsString(_handle);
    if (ptr == nullptr) return '';
    return ptr.toDartString();
  }

  /// Get the available languages as a list.
  List<String> getAvailableLanguages() {
    _checkNotDisposed();
    final vecPtr = _bindings.TessBaseAPIGetAvailableLanguagesAsVector(_handle);
    if (vecPtr == nullptr) return [];

    final languages = <String>[];
    var i = 0;
    while (vecPtr[i] != nullptr) {
      languages.add(vecPtr[i].toDartString());
      i++;
    }
    _bindings.TessDeleteTextArray(vecPtr);
    return languages;
  }

  /// Get the data path being used.
  String getDatapath() {
    _checkNotDisposed();
    final ptr = _bindings.TessBaseAPIGetDatapath(_handle);
    if (ptr == nullptr) return '';
    return ptr.toDartString();
  }

  /// Clear the adaptive classifier.
  void clearAdaptiveClassifier() {
    _checkNotInitialized();
    _bindings.TessBaseAPIClearAdaptiveClassifier(_handle);
  }

  /// Dispose the engine and free all native resources.
  void dispose() {
    if (_disposed) return;
    if (_handle != nullptr) {
      _bindings.TessBaseAPIDelete(_handle);
    }
    _disposed = true;
    _initialized = false;
  }

  void _checkNotDisposed() {
    if (_disposed) {
      throw StateError('TesseractEngine has been disposed');
    }
  }

  void _checkNotInitialized() {
    _checkNotDisposed();
    if (!_initialized) {
      throw StateError('TesseractEngine not initialized. Call init() first.');
    }
  }
}

/// Helper to find the tessdata directory on different platforms.
class TessdataPath {
  /// Try to locate the tessdata directory.
  ///
  /// Search order:
  /// 1. TESSDATA_PREFIX environment variable
  /// 2. Platform-specific default paths
  /// 3. Current working directory
  static String? findTessdataPath() {
    // Check environment variable
    final envPrefix = Platform.environment['TESSDATA_PREFIX'];
    if (envPrefix != null && envPrefix.isNotEmpty) {
      return envPrefix;
    }

    // Platform-specific defaults
    if (Platform.isLinux) {
      final paths = ['/usr/share/tesseract-ocr/', '/usr/share/tessdata/', '/usr/local/share/tessdata/'];
      for (final p in paths) {
        final dir = Directory(p);
        if (dir.existsSync()) return p;
      }
    } else if (Platform.isWindows) {
      final paths = [
        'C:\\Program Files\\Tesseract-OCR\\tessdata',
        'C:\\Program Files (x86)\\Tesseract-OCR\\tessdata',
      ];
      for (final p in paths) {
        final dir = Directory(p);
        if (dir.existsSync()) return p;
      }
    } else if (Platform.isAndroid) {
      // On Android, tessdata is typically bundled in the app's files directory
      return '/data/data/com.example/app_flutter/tessdata';
    }

    return null;
  }
}
