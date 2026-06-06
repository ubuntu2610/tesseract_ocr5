# Windows Setup for Tesseract OCR

## Prerequisites

1. Install Tesseract OCR for Windows:
   - Download from: https://github.com/UB-Mannheim/tesseract/wiki
   - During installation, **select additional languages**:
     - Chinese Simplified (chi_sim)
     - Chinese Traditional (chi_tra)
   - Note the installation path (default: `C:\Program Files\Tesseract-OCR`)

2. Set environment variables:
   ```
   TESSDATA_PREFIX=C:\Program Files\Tesseract-OCR
   ```
   Or add `C:\Program Files\Tesseract-OCR` to your PATH.

3. The following DLLs must be available:
   - `tesseract.dll` - Tesseract library
   - `leptonica.dll` - Leptonica image processing library

## Chinese Language Support

### Option 1: Install during Tesseract setup
During the Tesseract Windows installer, check the boxes for:
- Chinese Simplified
- Chinese Traditional

### Option 2: Manual download
1. Download traineddata files from GitHub:
   - Best accuracy (recommended): https://github.com/tesseract-ocr/tessdata_best
   - Fast: https://github.com/tesseract-ocr/tessdata_fast
2. Place `chi_sim.traineddata` and/or `chi_tra.traineddata` in:
   ```
   C:\Program Files\Tesseract-OCR\tessdata\
   ```

### Option 3: Auto-download at runtime
The example app can automatically download Chinese traineddata files
when "Auto-download" is enabled. Files are saved to the app's data directory.

## Running the Example

```bash
cd example
flutter run -d windows
```

## Troubleshooting

- If you get "Failed to load dynamic library", ensure `tesseract.dll` is in your PATH or in the same directory as the executable.
- If you get "tessdata not found", set the `TESSDATA_PREFIX` environment variable to point to the tessdata directory.
- For Chinese OCR, use LSTM Only engine mode for best accuracy.
- If Chinese characters are not recognized, verify `chi_sim.traineddata` exists in the tessdata directory.
