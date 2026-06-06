# Android Setup for Tesseract OCR

## Prerequisites

This example requires a pre-built `libtesseract.so` for the target Android architecture
(arm64-v8a, armeabi-v7a, x86_64) along with tessdata files.

## Chinese Language Support on Android / Android中文支持

Chinese traineddata files are large (~50MB for chi_sim with best accuracy).
You have several options:

### Option 1: Bundle in APK (simplest, increases APK size)

1. Download `chi_sim.traineddata` from:
   - Best: https://github.com/tesseract-ocr/tessdata_best/raw/main/chi_sim.traineddata
   - Fast: https://github.com/tesseract-ocr/tessdata_fast/raw/main/chi_sim.traineddata

2. Place in the assets directory:
   ```
   android/app/src/main/assets/tessdata/
   ├── eng.traineddata         (~10MB)
   ├── chi_sim.traineddata     (~50MB best, ~10MB fast)
   └── chi_tra.traineddata     (~50MB best, ~10MB fast)
   ```

3. Add to `pubspec.yaml`:
   ```yaml
   flutter:
     assets:
       - assets/tessdata/
   ```

### Option 2: Download at runtime (recommended for Chinese)

The example app supports auto-downloading traineddata files at runtime.
This keeps the APK small and downloads only the languages the user needs.

```dart
// In your app code:
final dataPath = await TessdataManager.initTessdata(
  languages: ['chi_sim'],
);

// Or download on demand:
await TessdataManager.downloadLanguageData(
  language: 'chi_sim',
  targetDir: dataPath,
  repo: TessdataRepo.best,  // Best accuracy for Chinese
);
```

### Option 3: Use ChineseOcr helper (easiest)

```dart
final ocr = ChineseOcr(
  simplified: true,
  includeEnglish: true,
);

await ocr.init(
  dataPath: dataPath,
  autoDownload: true,  // Automatically downloads chi_sim if missing
);

final result = ocr.recognizeImage(
  imageBytes: rgbaBytes,
  width: width,
  height: height,
);
```

## Pre-built Libraries

1. Download pre-built Tesseract Android libraries from:
   - https://github.com/adaptech-crypto/Tesseract4Android
   - Or build from source using the Android NDK

2. Place the `.so` files in your app's `jniLibs` directory:
   ```
   android/app/src/main/jniLibs/
   ├── arm64-v8a/
   │   └── libtesseract.so
   ├── armeabi-v7a/
   │   └── libtesseract.so
   └── x86_64/
       └── libtesseract.so
   ```

## Android Manifest

```xml
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.INTERNET" />
```

## Running the Example

```bash
cd example
flutter run -d <android-device-id>
```

## Troubleshooting

- If you get "dlopen failed", ensure the `.so` files are in the correct `jniLibs` subdirectory.
- If Chinese characters show as "???", the traineddata file may be corrupted or from the wrong repo.
  Use `TessdataRepo.best` for best Chinese accuracy.
- For large language files, runtime download is preferred over APK bundling to keep install size small.
