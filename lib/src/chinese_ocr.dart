import 'tesseract_engine.dart';
import 'enums.dart';
import 'tess_language.dart';
import 'tessdata_manager.dart';

/// High-level helper for Chinese OCR recognition.
///
/// Provides pre-configured settings optimized for Chinese text recognition,
/// including proper PSM mode, engine mode, and Tesseract variables.
///
/// Usage:
/// ```dart
/// final chineseOcr = ChineseOcr();
/// await chineseOcr.init(dataPath: '/path/to/tessdata');
/// final result = chineseOcr.recognizeImage(imageBytes: bytes, width: w, height: h);
/// print(result.text);
/// chineseOcr.dispose();
/// ```
class ChineseOcr {
  TesseractEngine? _engine;
  bool _isVertical = false;

  /// Create a Chinese OCR instance.
  ///
  /// [simplified] - true for Simplified Chinese (chi_sim), false for Traditional (chi_tra).
  /// [vertical] - true if the text is written vertically (top-to-bottom).
  /// [includeEnglish] - true to also recognize English text (recommended for mixed documents).
  /// [engineMode] - OCR engine mode. Defaults to LSTM only for best Chinese accuracy.
  ChineseOcr({
    bool simplified = true,
    bool vertical = false,
    bool includeEnglish = true,
    TessOcrEngineMode engineMode = TessOcrEngineMode.oemLstmOnly,
    TessPageSegMode pageSegMode = TessPageSegMode.psmAuto,
  })  : _simplified = simplified,
        _vertical = vertical,
        _includeEnglish = includeEnglish,
        _engineMode = engineMode,
        _pageSegMode = pageSegMode {
    _isVertical = vertical;
  }

  final bool _simplified;
  final bool _vertical;
  final bool _includeEnglish;
  final TessOcrEngineMode _engineMode;
  final TessPageSegMode _pageSegMode;

  /// Whether the engine has been initialized.
  bool get isInitialized => _engine?.isInitialized ?? false;

  /// Whether the engine has been disposed.
  bool get isDisposed => _engine?.isDisposed ?? true;

  /// Get the Tesseract version.
  String get version => _engine?.version ?? 'N/A';

  /// Build the language code string for this configuration.
  String get languageCode {
    final parts = <String>[];

    if (_simplified) {
      parts.add(_vertical ? TessLanguage.chineseSimplifiedVert : TessLanguage.chineseSimplified);
    } else {
      parts.add(_vertical ? TessLanguage.chineseTraditionalVert : TessLanguage.chineseTraditional);
    }

    if (_includeEnglish) {
      parts.add(TessLanguage.english);
    }

    return parts.join('+');
  }

  /// Initialize the Chinese OCR engine.
  ///
  /// This automatically:
  /// 1. Downloads chi_sim/chi_tra traineddata if not present (optional)
  /// 2. Sets up the engine with Chinese-optimized parameters
  /// 3. Configures Tesseract variables for best Chinese recognition
  ///
  /// [dataPath] - Path to tessdata parent directory. If null, auto-detected.
  /// [autoDownload] - If true, automatically download missing traineddata files.
  /// [downloadProgress] - Optional callback for download progress (0.0 - 1.0).
  Future<void> init({
    String? dataPath,
    bool autoDownload = false,
    void Function(double progress)? downloadProgress,
  }) async {
    _engine = TesseractEngine();

    // Resolve data path
    var resolvedPath = dataPath ?? TessdataPath.findTessdataPath();

    // On mobile, prepare tessdata directory
    if (resolvedPath == null) {
      resolvedPath = await TessdataManager.initTessdata(
        languages: _languageCodes,
      );
    }

    // Auto-download Chinese traineddata if needed
    if (autoDownload && resolvedPath != null) {
      for (final lang in _languageCodes) {
        if (!TessdataManager.isLanguageAvailable(lang, resolvedPath)) {
          downloadProgress?.call(0.0);
          try {
            await TessdataManager.downloadLanguageData(
              language: lang,
              targetDir: resolvedPath,
            );
            downloadProgress?.call(1.0);
          } catch (e) {
            throw StateError(
              'Failed to download traineddata for "$lang": $e\n'
              'Please manually download from:\n'
              '  https://github.com/tesseract-ocr/tessdata/raw/main/$lang.traineddata\n'
              'And place it in: $resolvedPath/tessdata/',
            );
          }
        }
      }
    }

    // Initialize engine
    await _engine!.init(
      dataPath: resolvedPath,
      language: languageCode,
      mode: _engineMode,
      variables: _chineseOptimizedVariables,
    );

    // Set page segmentation mode
    _engine!.setPageSegMode(_isVertical ? TessPageSegMode.psmSingleBlockVertText : _pageSegMode);
  }

  /// The language codes needed for this configuration.
  List<String> get _languageCodes {
    final codes = <String>[];
    if (_simplified) {
      codes.add(_vertical ? TessLanguage.chineseSimplifiedVert : TessLanguage.chineseSimplified);
    } else {
      codes.add(_vertical ? TessLanguage.chineseTraditionalVert : TessLanguage.chineseTraditional);
    }
    if (_includeEnglish) {
      codes.add(TessLanguage.english);
    }
    return codes;
  }

  /// Tesseract variables optimized for Chinese text recognition.
  Map<String, String> get _chineseOptimizedVariables => {
        // Preserve inter-character spaces (Chinese doesn't use spaces between chars)
        'preserve_interword_spaces': '1',

        // Enable CJK word segmentation
        'cjk_enable_font': '1',

        // Better handling of Chinese punctuation
        'chinese_punctuation': '1',

        // Disable dictionary correction for Chinese (it can mangle characters)
        'load_system_dawg': '0',
        'load_freq_dawg': '0',
      };

  /// Perform OCR on raw image bytes.
  ///
  /// [imageBytes] - Raw pixel data (RGBA recommended).
  /// [width] - Image width in pixels.
  /// [height] - Image height in pixels.
  /// [bytesPerPixel] - Bytes per pixel (4=RGBA, 3=RGB, 1=grayscale).
  /// [includeHocr] - Whether to include HOCR output.
  OcrResult recognizeImage({
    required List<int> imageBytes,
    required int width,
    required int height,
    int bytesPerPixel = 4,
    bool includeHocr = false,
  }) {
    if (_engine == null || !_engine!.isInitialized) {
      throw StateError('ChineseOcr not initialized. Call init() first.');
    }
    return _engine!.ocrFromBytes(
      imageBytes: imageBytes is! List<int>
          ? List<int>.from(imageBytes)
          : imageBytes,
      width: width,
      height: height,
      bytesPerPixel: bytesPerPixel,
      includeHocr: includeHocr,
    );
  }

  /// Perform OCR on an image file.
  OcrResult recognizeFile(String path, {bool includeHocr = false}) {
    if (_engine == null || !_engine!.isInitialized) {
      throw StateError('ChineseOcr not initialized. Call init() first.');
    }
    return _engine!.ocrFromFile(path, includeHocr: includeHocr);
  }

  /// Set a custom page segmentation mode.
  void setPageSegMode(TessPageSegMode mode) {
    _engine?.setPageSegMode(mode);
  }

  /// Set a custom Tesseract variable.
  bool setVariable(String name, String value) {
    return _engine?.setVariable(name, value) ?? false;
  }

  /// Dispose the engine and free resources.
  void dispose() {
    _engine?.dispose();
    _engine = null;
  }
}
