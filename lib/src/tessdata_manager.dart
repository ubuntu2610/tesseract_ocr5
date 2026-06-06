import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tessdata_repo.dart';

/// Utility class for managing tessdata files on different platforms.
///
/// On Android, tessdata must be copied from assets to the app's internal
/// storage because Tesseract cannot read directly from the APK's asset bundle.
class TessdataManager {
  static const String _tessdataDir = 'tessdata';

  /// Initialize tessdata for the current platform.
  ///
  /// On Android, this copies tessdata from assets to internal storage.
  /// On desktop platforms, this is a no-op (tessdata should be installed
  /// system-wide or specified via TESSDATA_PREFIX).
  ///
  /// Returns the path to the tessdata parent directory.
  static Future<String> initTessdata({
    List<String> languages = const ['eng'],
  }) async {
    if (Platform.isAndroid) {
      return _initAndroidTessdata(languages: languages);
    } else if (Platform.isIOS) {
      return _initIOSTessdata(languages: languages);
    } else {
      // Desktop: tessdata is expected to be installed system-wide
      final env = Platform.environment['TESSDATA_PREFIX'];
      if (env != null) return env;

      if (Platform.isLinux) {
        final candidates = [
          '/usr/share/tesseract-ocr',
          '/usr/share/tessdata',
          '/usr/local/share/tessdata',
        ];
        for (final c in candidates) {
          if (Directory(c).existsSync()) return c;
        }
      }
      return '.';
    }
  }

  static Future<String> _initAndroidTessdata({
    List<String> languages = const ['eng'],
  }) async {
    final appDir = await getApplicationDocumentsDirectory();
    final tessdataPath = p.join(appDir.path, _tessdataDir);
    final tessdataDirectory = Directory(tessdataPath);

    if (!tessdataDirectory.existsSync()) {
      tessdataDirectory.createSync(recursive: true);
    }

    for (final lang in languages) {
      final fileName = '$lang.traineddata';
      final targetFile = File(p.join(tessdataPath, fileName));

      if (!targetFile.existsSync()) {
        try {
          final data = await rootBundle.load('assets/$_tessdataDir/$fileName');
          await targetFile.writeAsBytes(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          );
        } catch (e) {
          // Asset not found - user may need to download it separately
          print('Warning: Could not copy $fileName from assets: $e');
        }
      }
    }

    return appDir.path;
  }

  static Future<String> _initIOSTessdata({
    List<String> languages = const ['eng'],
  }) async {
    final appDir = await getApplicationDocumentsDirectory();
    final tessdataPath = p.join(appDir.path, _tessdataDir);
    final tessdataDirectory = Directory(tessdataPath);

    if (!tessdataDirectory.existsSync()) {
      tessdataDirectory.createSync(recursive: true);
    }

    for (final lang in languages) {
      final fileName = '$lang.traineddata';
      final targetFile = File(p.join(tessdataPath, fileName));

      if (!targetFile.existsSync()) {
        try {
          final data = await rootBundle.load('assets/$_tessdataDir/$fileName');
          await targetFile.writeAsBytes(
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          );
        } catch (e) {
          print('Warning: Could not copy $fileName from assets: $e');
        }
      }
    }

    return appDir.path;
  }

  /// Download a traineddata file from the Tesseract GitHub releases.
  ///
  /// This is useful for adding languages at runtime without bundling them.
  ///
  /// [language] - Language code, e.g. 'chi_sim', 'eng'.
  /// [targetDir] - Parent directory containing the tessdata subdirectory.
  /// [repo] - Which tessdata repository to download from.
  ///   - [TessdataRepo.best]: Best accuracy (recommended for Chinese/CJK, ~50MB).
  ///   - [TessdataRepo.fast]: Fastest speed (~10MB for Chinese).
  ///   - [TessdataRepo.standard]: Standard balance (~30MB for Chinese).
  ///
  /// For Chinese text, [TessdataRepo.best] is strongly recommended for
  /// acceptable recognition quality. The fast models have significantly
  /// lower accuracy for CJK characters.
  static Future<String> downloadLanguageData({
    required String language,
    required String targetDir,
    TessdataRepo repo = TessdataRepo.best,
  }) async {
    final url = 'https://github.com/tesseract-ocr/${repo.name}/raw/main/$language.traineddata';
    final targetPath = p.join(targetDir, _tessdataDir, '$language.traineddata');
    final targetFile = File(targetPath);

    if (targetFile.existsSync()) return targetPath;

    // Ensure the tessdata directory exists
    final dir = Directory(p.join(targetDir, _tessdataDir));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }

    // Use HttpClient to download
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close();
      final bytes = await response.fold<BytesBuilder>(
        BytesBuilder(),
        (b, d) => b..add(d),
      );
      await targetFile.writeAsBytes(bytes.toBytes());
      return targetPath;
    } finally {
      client.close();
    }
  }

  /// Check if a specific language's traineddata file exists.
  static bool isLanguageAvailable(String language, String dataPath) {
    final file = File(p.join(dataPath, _tessdataDir, '$language.traineddata'));
    return file.existsSync();
  }

  /// List available languages in the tessdata directory.
  static List<String> listAvailableLanguages(String dataPath) {
    final dir = Directory(p.join(dataPath, _tessdataDir));
    if (!dir.existsSync()) return [];

    return dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.traineddata'))
        .map((f) => p.basename(f.path).replaceAll('.traineddata', ''))
        .toList();
  }
}
