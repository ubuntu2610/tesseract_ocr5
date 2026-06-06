import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';

void main() {
  runApp(const OcrExampleApp());
}

class OcrExampleApp extends StatelessWidget {
  const OcrExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tesseract OCR 示例 / Example',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const OcrHomePage(),
    );
  }
}

class OcrHomePage extends StatefulWidget {
  const OcrHomePage({super.key});

  @override
  State<OcrHomePage> createState() => _OcrHomePageState();
}

class _OcrHomePageState extends State<OcrHomePage> {
  // Generic engine for any language
  TesseractEngine? _engine;
  // Dedicated Chinese OCR helper
  ChineseOcr? _chineseOcr;
  bool _useChineseHelper = true;

  bool _isInitializing = false;
  bool _isProcessing = false;
  bool _isDownloading = false;
  double _downloadProgress = 0;
  String _status = '未初始化 / Not initialized';
  String _resultText = '';
  int _meanConfidence = 0;
  String? _selectedImagePath;
  String _selectedLanguage = 'chi_sim';
  TessOcrEngineMode _selectedEngineMode = TessOcrEngineMode.oemLstmOnly;
  TessPageSegMode _selectedPsm = TessPageSegMode.psmAuto;
  bool _autoDownload = true;
  TessdataRepo _selectedRepo = TessdataRepo.best;

  @override
  void dispose() {
    _engine?.dispose();
    _chineseOcr?.dispose();
    super.dispose();
  }

  Future<String?> _resolveDataPath() async {
    var dataPath = TessdataPath.findTessdataPath();
    if (dataPath == null) {
      if (Platform.isAndroid || Platform.isIOS) {
        dataPath = await TessdataManager.initTessdata(
          languages: _selectedLanguage.split('+'),
        );
      }
    }
    return dataPath;
  }

  Future<void> _initEngine() async {
    setState(() {
      _isInitializing = true;
      _status = '初始化中... / Initializing...';
    });

    try {
      final dataPath = await _resolveDataPath();

      if (_useChineseHelper && TessLanguage.isChinese(_selectedLanguage)) {
        // Use the ChineseOcr helper for Chinese languages
        final simplified = _selectedLanguage.contains('chi_sim');
        final vertical = _selectedLanguage.contains('_vert');
        final includeEnglish = _selectedLanguage.contains('eng');

        _chineseOcr = ChineseOcr(
          simplified: simplified,
          vertical: vertical,
          includeEnglish: includeEnglish,
          engineMode: _selectedEngineMode,
          pageSegMode: _psm,
        );

        if (_autoDownload) {
          setState(() {
            _isDownloading = true;
            _status = '下载中文语言包... / Downloading Chinese language data...';
          });
        }

        await _chineseOcr!.init(
          dataPath: dataPath,
          autoDownload: _autoDownload,
          downloadProgress: (progress) {
            setState(() {
              _downloadProgress = progress;
              _status = '下载中... ${(progress * 100).toStringAsFixed(0)}% / Downloading...';
            });
          },
        );

        _engine = null;
        setState(() {
          _isDownloading = false;
          _status = '已初始化 (中文模式) / Initialized (Chinese mode) - Tesseract ${_chineseOcr!.version}\n'
              '语言/Language: ${TessLanguage.displayName(_chineseOcr!.languageCode)}';
          _isInitializing = false;
        });
      } else {
        // Use the generic TesseractEngine
        _engine = TesseractEngine();

        if (_autoDownload && dataPath != null) {
          for (final lang in _selectedLanguage.split('+')) {
            if (!TessdataManager.isLanguageAvailable(lang, dataPath)) {
              setState(() {
                _isDownloading = true;
                _status = '下载 $lang 语言包... / Downloading $lang data...';
              });
              await TessdataManager.downloadLanguageData(
                language: lang,
                targetDir: dataPath,
                repo: _selectedRepo,
              );
            }
          }
        }

        await _engine!.init(
          dataPath: dataPath,
          language: _selectedLanguage,
          mode: _selectedEngineMode,
        );

        _chineseOcr = null;
        setState(() {
          _isDownloading = false;
          _status = '已初始化 / Initialized - Tesseract ${_engine!.version}\n'
              '语言/Language: ${TessLanguage.displayName(_selectedLanguage)}';
          _isInitializing = false;
        });
      }
    } catch (e) {
      setState(() {
        _isDownloading = false;
        _status = '初始化失败 / Init failed: $e';
        _isInitializing = false;
      });
    }
  }

  TessPageSegMode get _psm {
    // Auto-select vertical mode for Chinese vertical text
    if (TessLanguage.isVertical(_selectedLanguage)) {
      return TessPageSegMode.psmSingleBlockVertText;
    }
    return _selectedPsm;
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedImagePath = result.files.single.path;
      });
    }
  }

  Future<void> _performOcr() async {
    final engine = _chineseOcr ?? _engine;
    if (engine == null || !engine.isInitialized) {
      _showSnackBar('引擎未初始化 / Engine not initialized');
      return;
    }
    if (_selectedImagePath == null) {
      _showSnackBar('未选择图片 / No image selected');
      return;
    }

    setState(() {
      _isProcessing = true;
      _status = '识别中... / Processing OCR...';
    });

    try {
      final file = File(_selectedImagePath!);
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) {
        throw Exception('Failed to decode image');
      }

      final rgbaBytes = image.convert(numChannels: 4).buffer.asUint8List();

      late OcrResult result;

      if (_chineseOcr != null && _chineseOcr!.isInitialized) {
        result = _chineseOcr!.recognizeImage(
          imageBytes: rgbaBytes,
          width: image.width,
          height: image.height,
          bytesPerPixel: 4,
        );
      } else if (_engine != null && _engine!.isInitialized) {
        _engine!.setPageSegMode(_psm);
        result = _engine!.ocrFromBytes(
          imageBytes: rgbaBytes,
          width: image.width,
          height: image.height,
          bytesPerPixel: 4,
        );
      } else {
        throw StateError('No engine available');
      }

      setState(() {
        _resultText = result.text;
        _meanConfidence = result.meanConfidence;
        _status = '识别完成 / Done (置信度/confidence: ${result.meanConfidence}%)';
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _status = '识别失败 / OCR failed: $e';
        _isProcessing = false;
      });
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tesseract OCR'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showAboutDialog(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Platform info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  '平台/Platform: ${Platform.operatingSystem}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Engine initialization
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('引擎设置 / Engine Setup', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),

                    // Chinese helper toggle
                    SwitchListTile(
                      title: const Text('中文优化模式 / Chinese Optimized'),
                      subtitle: const Text('自动配置中文识别参数 / Auto-configure for Chinese'),
                      value: _useChineseHelper,
                      onChanged: (v) => setState(() => _useChineseHelper = v),
                    ),
                    const SizedBox(height: 4),

                    DropdownButtonFormField<String>(
                      value: _selectedLanguage,
                      decoration: const InputDecoration(
                        labelText: '语言 / Language',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'chi_sim', child: Text('简体中文 (chi_sim)')),
                        DropdownMenuItem(value: 'chi_tra', child: Text('繁體中文 (chi_tra)')),
                        DropdownMenuItem(value: 'chi_sim_vert', child: Text('简体中文竖排 (chi_sim_vert)')),
                        DropdownMenuItem(value: 'chi_tra_vert', child: Text('繁體中文豎排 (chi_tra_vert)')),
                        DropdownMenuItem(value: 'chi_sim+eng', child: Text('简体中文+English')),
                        DropdownMenuItem(value: 'chi_tra+eng', child: Text('繁體中文+English')),
                        DropdownMenuItem(value: 'eng', child: Text('English (eng)')),
                        DropdownMenuItem(value: 'jpn', child: Text('日本語 (jpn)')),
                        DropdownMenuItem(value: 'kor', child: Text('한국어 (kor)')),
                        DropdownMenuItem(value: 'fra', child: Text('Français (fra)')),
                        DropdownMenuItem(value: 'deu', child: Text('Deutsch (deu)')),
                        DropdownMenuItem(value: 'spa', child: Text('Español (spa)')),
                      ],
                      onChanged: (v) => setState(() => _selectedLanguage = v!),
                    ),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<TessOcrEngineMode>(
                      value: _selectedEngineMode,
                      decoration: const InputDecoration(
                        labelText: '引擎模式 / Engine Mode',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: TessOcrEngineMode.oemDefault, child: Text('Default')),
                        DropdownMenuItem(value: TessOcrEngineMode.oemLstmOnly, child: Text('LSTM Only (推荐中文/Recommended)')),
                        DropdownMenuItem(value: TessOcrEngineMode.oemTesseractOnly, child: Text('Legacy Only')),
                        DropdownMenuItem(value: TessOcrEngineMode.oemTesseractLstmCombined, child: Text('LSTM + Legacy')),
                      ],
                      onChanged: (v) => setState(() => _selectedEngineMode = v!),
                    ),
                    const SizedBox(height: 8),

                    // Auto-download toggle
                    SwitchListTile(
                      title: const Text('自动下载语言包 / Auto-download'),
                      subtitle: const Text('首次使用时自动下载 / Auto-download on first use'),
                      value: _autoDownload,
                      onChanged: (v) => setState(() => _autoDownload = v),
                    ),

                    if (_autoDownload) ...[
                      const SizedBox(height: 4),
                      DropdownButtonFormField<TessdataRepo>(
                        value: _selectedRepo,
                        decoration: const InputDecoration(
                          labelText: '模型精度 / Model Quality',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: TessdataRepo.best,
                            child: Text('Best - 最高精度/Best accuracy (推荐中文)'),
                          ),
                          DropdownMenuItem(
                            value: TessdataRepo.fast,
                            child: Text('Fast - 最快速度/Fastest speed'),
                          ),
                          DropdownMenuItem(
                            value: TessdataRepo.standard,
                            child: Text('Standard - 标准/Standard'),
                          ),
                        ],
                        onChanged: (v) => setState(() => _selectedRepo = v!),
                      ),
                    ],

                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _isInitializing ? null : _initEngine,
                        icon: _isInitializing
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.play_arrow),
                        label: Text(_isInitializing
                            ? '初始化中... / Initializing...'
                            : '初始化引擎 / Initialize Engine'),
                      ),
                    ),

                    if (_isDownloading) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: _downloadProgress),
                      const SizedBox(height: 4),
                      Text(
                        '下载中文语言包约需50MB空间\n'
                        'Chinese language data ~50MB download',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Image selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('图片 / Image', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickImage,
                            icon: const Icon(Icons.image),
                            label: const Text('选择图片 / Pick'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: _isProcessing ? null : _performOcr,
                            icon: _isProcessing
                                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                : const Icon(Icons.text_fields),
                            label: Text(_isProcessing ? '识别中...' : '开始识别 / OCR'),
                          ),
                        ),
                      ],
                    ),
                    if (_selectedImagePath != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '已选/Selected: ${_selectedImagePath!.split(Platform.pathSeparator).last}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Page Seg Mode
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('页面分割模式 / Page Seg Mode', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<TessPageSegMode>(
                      value: _selectedPsm,
                      decoration: const InputDecoration(
                        labelText: 'PSM',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: TessPageSegMode.psmAuto, child: Text('Auto (3) - 自动')),
                        DropdownMenuItem(value: TessPageSegMode.psmSingleColumn, child: Text('Single Column (4)')),
                        DropdownMenuItem(value: TessPageSegMode.psmSingleBlockVertText, child: Text('Vert Text (5) - 竖排文本')),
                        DropdownMenuItem(value: TessPageSegMode.psmSingleBlock, child: Text('Single Block (6)')),
                        DropdownMenuItem(value: TessPageSegMode.psmSingleLine, child: Text('Single Line (7)')),
                        DropdownMenuItem(value: TessPageSegMode.psmSingleWord, child: Text('Single Word (8)')),
                        DropdownMenuItem(value: TessPageSegMode.psmSingleChar, child: Text('Single Char (10) - 单字识别')),
                        DropdownMenuItem(value: TessPageSegMode.psmSparseText, child: Text('Sparse Text (11) - 稀疏文本')),
                        DropdownMenuItem(value: TessPageSegMode.psmRawLine, child: Text('Raw Line (13)')),
                      ],
                      onChanged: (v) => setState(() => _selectedPsm = v!),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '中文提示：竖排文字请选 Vert Text (5)，单字识别请选 Single Char (10)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Status
            Card(
              color: Theme.of(context).colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Theme.of(context).colorScheme.onSecondaryContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _status,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSecondaryContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Result
            if (_resultText.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('识别结果 / Result', style: Theme.of(context).textTheme.titleMedium),
                          const Spacer(),
                          Chip(
                            label: Text('置信度: $_meanConfidence%'),
                            avatar: Icon(
                              _meanConfidence > 80 ? Icons.check_circle : Icons.warning,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: SelectableText(
                          _resultText,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                // Use a font that supports CJK characters
                                fontFamily: 'NotoSansSC',
                                height: 1.8,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('关于 / About'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tesseract OCR Flutter 示例'),
              const SizedBox(height: 8),
              Text('Tesseract Version: ${_chineseOcr?.version ?? _engine?.version ?? "N/A"}'),
              Text('Platform: ${Platform.operatingSystem}'),
              const SizedBox(height: 12),
              const Text('中文OCR安装 / Chinese OCR Setup:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              if (Platform.isLinux) ...[
                const Text('Ubuntu/Debian:'),
                SelectableText(
                  '  sudo apt install libtesseract-dev\n'
                  '  sudo apt install tesseract-ocr-chi-sim\n'
                  '  sudo apt install tesseract-ocr-chi-tra',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (Platform.isWindows) ...[
                const Text('Windows:'),
                const Text('  1. 安装 Tesseract (UB Mannheim builds)'),
                const Text('  2. 安装时勾选 Chinese Simplified/Traditional'),
                const Text('  3. 或手动下载 traineddata 到 tessdata 目录'),
                const Text('  4. 设置 TESSDATA_PREFIX 环境变量'),
              ],
              if (Platform.isAndroid) ...[
                const Text('Android:'),
                const Text('  使用自动下载功能，或手动将 chi_sim.traineddata'),
                const Text('  放入 assets/tessdata/ 目录 (~50MB)'),
              ],
              const SizedBox(height: 12),
              const Text('提示 / Tips:'),
              const Text('  - 中文识别推荐使用 LSTM Only 模式'),
              const Text('  - 使用 Best 模型可获得最高准确率'),
              const Text('  - 竖排文本请选择 Vert Text PSM'),
              const Text('  - 中英混排请选择 chi_sim+eng'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
