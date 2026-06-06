# Linux Setup for Tesseract OCR

## Prerequisites (Debian/Ubuntu)

```bash
# Install Tesseract and development headers
sudo apt-get update
sudo apt-get install -y libtesseract-dev tesseract-ocr

# English language data
sudo apt-get install -y tesseract-ocr-eng

# Chinese language data (简体中文 + 繁體中文)
sudo apt-get install -y tesseract-ocr-chi-sim tesseract-ocr-chi-tra

# Other CJK languages
sudo apt-get install -y tesseract-ocr-jpn tesseract-ocr-kor

# Verify installation
tesseract --version
tesseract --list-langs  # Should show chi_sim, chi_tra, eng, etc.
```

## Prerequisites (Fedora/RHEL)

```bash
sudo dnf install -y tesseract-devel tesseract tesseract-langpack-eng
sudo dnf install -y tesseract-langpack-chi_sim tesseract-langpack-chi_tra
```

## Prerequisites (Arch Linux)

```bash
sudo pacman -S tesseract tesseract-data-eng tesseract-data-chi_sim tesseract-data-chi_tra
```

## Running the Example

```bash
cd example
flutter run -d linux
```

## Chinese OCR Tips / 中文OCR提示

- 使用 LSTM Only 引擎模式可获得最佳中文识别效果
- 对于竖排中文文本，选择 PSM Vert Text (5)
- 中英混排文档请使用 `chi_sim+eng` 语言组合
- 如果识别率低，尝试使用 tessdata_best 模型：
  ```bash
  # 手动下载最佳精度模型
  cd /usr/share/tesseract-ocr/5/tessdata/  # 路径可能不同
  sudo wget https://github.com/tesseract-ocr/tessdata_best/raw/main/chi_sim.traineddata
  sudo wget https://github.com/tesseract-ocr/tessdata_best/raw/main/chi_tra.traineddata
  ```

## Troubleshooting

- If you get "Failed to load dynamic library", ensure libtesseract.so is installed:
  ```bash
  ldconfig -p | grep libtesseract
  ```
  If not found, run `sudo ldconfig`.

- Check available languages:
  ```bash
  tesseract --list-langs
  ```
  If Chinese languages are missing, install the language packs as shown above.
