import 'enums.dart';

/// A single OCR word with its bounding box and confidence.
class OcrWord {
  final String text;
  final int left;
  final int top;
  final int right;
  final int bottom;
  final double confidence;

  const OcrWord({
    required this.text,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.confidence,
  });

  int get width => right - left;
  int get height => bottom - top;

  @override
  String toString() => 'OcrWord("$text", conf=$confidence, rect=[$left,$top,$right,$bottom])';
}

/// A line of OCR text containing words.
class OcrLine {
  final String text;
  final List<OcrWord> words;
  final int left;
  final int top;
  final int right;
  final int bottom;

  const OcrLine({
    required this.text,
    required this.words,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  @override
  String toString() => 'OcrLine("$text", ${words.length} words)';
}

/// A paragraph of OCR text.
class OcrParagraph {
  final String text;
  final List<OcrLine> lines;
  final int left;
  final int top;
  final int right;
  final int bottom;

  const OcrParagraph({
    required this.text,
    required this.lines,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  @override
  String toString() => 'OcrParagraph("$text", ${lines.length} lines)';
}

/// Complete OCR result from a page.
class OcrResult {
  /// Full text of the page.
  final String text;

  /// Mean confidence (0-100).
  final int meanConfidence;

  /// Per-word confidence values.
  final List<int> wordConfidences;

  /// Words extracted at symbol/word level.
  final List<OcrWord> words;

  /// Lines extracted at textline level.
  final List<OcrLine> lines;

  /// Paragraphs extracted at paragraph level.
  final List<OcrParagraph> paragraphs;

  /// HOCR output (if requested).
  final String? hocr;

  /// Page segmentation mode used.
  final TessPageSegMode pageSegMode;

  /// OCR engine mode used.
  final TessOcrEngineMode engineMode;

  /// Language used for recognition.
  final String language;

  const OcrResult({
    required this.text,
    required this.meanConfidence,
    required this.wordConfidences,
    required this.words,
    required this.lines,
    required this.paragraphs,
    this.hocr,
    required this.pageSegMode,
    required this.engineMode,
    required this.language,
  });

  bool get isEmpty => text.isEmpty;
  bool get isNotEmpty => text.isNotEmpty;

  @override
  String toString() => 'OcrResult(text="$text", conf=$meanConfidence, ${words.length} words)';
}
