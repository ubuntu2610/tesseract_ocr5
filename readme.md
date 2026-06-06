 结构

  tesseract_ocr5/
  ├── lib/
  │   ├── tesseract_ocr.dart                    # 主库入口
  │   └── src/
  │       ├── bindings/
  │       │   └── tesseract_bindings.dart       # 完整的 Tesseract C API FFI 绑定
  │       ├── enums.dart                        # 所有 8 个 Tesseract 枚举
  │       ├── ocr_result.dart                   # OcrResult, OcrWord, OcrLine, OcrParagraph
  │       ├── tesseract_engine.dart             # 高级 TesseractEngine 封装
  │       └── tessdata_manager.dart             # 跨平台 tessdata 管理
  ├── windows/                                  # Windows FFI 插件存根
  ├── linux/                                    # Linux FFI 插件存根
  ├── android/                                  # Android FFI 插件
  ├── example/
  │   ├── lib/main.dart                         # 完整的 Flutter 示例应用
  │   ├── windows/                              # Windows 设置和文档
  │   ├── linux/                                # Linux 设置和文档
  │   └── android/                              # Android 设置、清单和文档
  ├── test/tesseract_ocr_test.dart              # 单元测试 (9 个测试通过)
  ├── pubspec.yaml
  └── CHANGELOG.md

  关键功能

  - 纯 Dart FFI：所有绑定都通过 dart:ffi 实现 — 不涉及平台通道，不包含 Kotlin/Swift 代码
  - 完整的 C API 覆盖：capi.h 中的所有函数都已绑定（基础 API、渲染器、迭代器、监视器）
  - 高级 TesseractEngine API：init()、setImageFromBytes()、performOcr()、ocrFromBytes()、ocrFromFile()、dispose() 等
  - 结构化结果：OcrResult 包含文本、置信度、OcrWord 列表（带边界框）、HOCR 输出
  - 跨平台：Windows (tesseract.dll)、Linux (libtesseract.so)、Android (libtesseract.so)
  - TessdataManager：在 Android 上将 tessdata 从资产复制到内部存储，下载语言数据
  - 示例应用：图像选择器、语言/引擎/PSM/PSM/引擎/PSM 选择、OCR 处理、显示结果

  前提条件

  - Linux：sudo apt install libtesseract-dev tesseract-ocr-eng
  - Windows：从 UB Mannheim 安装 Tesseract，将 tesseract.dll 添加到 PATH
  - Android：将 libtesseract.so 捆绑在 jniLibs/ 中，将 tessdata 捆绑在 assets/ 中
 中文OCR支持新增内容

  新增文件

  - lib/src/tess_language.dart - 语言常量类，包含中文语言代码、显示名称、检测工具
  - lib/src/chinese_ocr.dart - 中文OCR专用类，预配置优化参数
  - lib/src/tessdata_repo.dart - 模型仓库选择枚举（best/fast/standard）
  - test/chinese_ocr_test.dart - ChineseOcr的Flutter测试

  ChineseOcr 高级助手类

  final ocr = ChineseOcr(
    simplified: true,       // 简体中文
    vertical: false,        // 横排
    includeEnglish: true,   // 中英混排
    engineMode: TessOcrEngineMode.oemLstmOnly,  // LSTM模式
  );

  await ocr.init(
    dataPath: '/path/to/tessdata',
    autoDownload: true,  // 自动下载chi_sim.traineddata
  );

  final result = ocr.recognizeImage(
    imageBytes: rgbaBytes,
    width: width,
    height: height,
  );
  print(result.text);
  ocr.dispose();

  关键特性

  - 4种中文变体：chi_sim(简体)、chi_tra(繁体)、chi_sim_vert(竖排简体)、chi_tra_vert(竖排繁体)
  - 中英混排：chi_sim+eng 组合语言支持
  - 自动下载：运行时自动下载traineddata文件，支持3种精度仓库选择
  - 中文优化参数：自动禁用字典校正、保留字间空格、启用CJK字体
  - 竖排文本：自动选择 psmSingleBlockVertText PSM模式
  - 语言工具：TessLanguage.isChinese()、TessLanguage.displayName('chi_sim') → 简体中文
  - 中英双语界面：示例应用UI包含中英文提示

