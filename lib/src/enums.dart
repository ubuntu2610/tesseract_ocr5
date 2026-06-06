/// OCR engine mode.
enum TessOcrEngineMode {
  oemTesseractOnly(0),
  oemLstmOnly(1),
  oemTesseractLstmCombined(2),
  oemDefault(3);

  const TessOcrEngineMode(this.value);
  final int value;

  static TessOcrEngineMode fromValue(int value) =>
      TessOcrEngineMode.values.firstWhere(
        (e) => e.value == value,
        orElse: () => TessOcrEngineMode.oemDefault,
      );
}

/// Page segmentation mode.
enum TessPageSegMode {
  psmOsdOnly(0),
  psmAutoOsd(1),
  psmAutoOnly(2),
  psmAuto(3),
  psmSingleColumn(4),
  psmSingleBlockVertText(5),
  psmSingleBlock(6),
  psmSingleLine(7),
  psmSingleWord(8),
  psmCircleWord(9),
  psmSingleChar(10),
  psmSparseText(11),
  psmSparseTextOsd(12),
  psmRawLine(13),
  psmCount(14);

  const TessPageSegMode(this.value);
  final int value;

  static TessPageSegMode fromValue(int value) => TessPageSegMode.values.firstWhere(
        (e) => e.value == value,
        orElse: () => TessPageSegMode.psmAuto,
      );
}

/// Page iterator level.
enum TessPageIteratorLevel {
  rilBlock(0),
  rilPara(1),
  rilTextline(2),
  rilWord(3),
  rilSymbol(4);

  const TessPageIteratorLevel(this.value);
  final int value;

  static TessPageIteratorLevel fromValue(int value) =>
      TessPageIteratorLevel.values.firstWhere(
        (e) => e.value == value,
        orElse: () => TessPageIteratorLevel.rilWord,
      );
}

/// Poly block type.
enum TessPolyBlockType {
  ptUnknown(0),
  ptFlowingText(1),
  ptHeadingText(2),
  ptPulloutText(3),
  ptEquation(4),
  ptInlineEquation(5),
  ptTable(6),
  ptVerticalText(7),
  ptCaptionText(8),
  ptFlowingImage(9),
  ptHeadingImage(10),
  ptPulloutImage(11),
  ptHorzLine(12),
  ptVertLine(13),
  ptNoise(14),
  ptCount(15);

  const TessPolyBlockType(this.value);
  final int value;
}

/// Page orientation.
enum TessOrientation {
  orientationPageUp(0),
  orientationPageRight(1),
  orientationPageDown(2),
  orientationPageLeft(3);

  const TessOrientation(this.value);
  final int value;
}

/// Paragraph justification.
enum TessParagraphJustification {
  justificationUnknown(0),
  justificationLeft(1),
  justificationCenter(2),
  justificationRight(3);

  const TessParagraphJustification(this.value);
  final int value;
}

/// Writing direction.
enum TessWritingDirection {
  writingDirectionLeftToRight(0),
  writingDirectionRightToLeft(1),
  writingDirectionTopToBottom(2);

  const TessWritingDirection(this.value);
  final int value;
}

/// Textline order.
enum TessTextlineOrder {
  textlineOrderLeftToRight(0),
  textlineOrderRightToLeft(1),
  textlineOrderTopToBottom(2);

  const TessTextlineOrder(this.value);
  final int value;
}
