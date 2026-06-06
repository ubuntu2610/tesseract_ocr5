import 'package:test/test.dart';
import 'package:tesseract_ocr/src/enums.dart';
import 'package:tesseract_ocr/src/ocr_result.dart';
import 'package:tesseract_ocr/src/tess_language.dart';
import 'package:tesseract_ocr/src/tessdata_repo.dart';

void main() {
  group('TessOcrEngineMode', () {
    test('values match C API constants', () {
      expect(TessOcrEngineMode.oemTesseractOnly.value, equals(0));
      expect(TessOcrEngineMode.oemLstmOnly.value, equals(1));
      expect(TessOcrEngineMode.oemTesseractLstmCombined.value, equals(2));
      expect(TessOcrEngineMode.oemDefault.value, equals(3));
    });

    test('fromValue returns correct enum', () {
      expect(TessOcrEngineMode.fromValue(1), equals(TessOcrEngineMode.oemLstmOnly));
      expect(TessOcrEngineMode.fromValue(99), equals(TessOcrEngineMode.oemDefault));
    });
  });

  group('TessPageSegMode', () {
    test('values match C API constants', () {
      expect(TessPageSegMode.psmOsdOnly.value, equals(0));
      expect(TessPageSegMode.psmAuto.value, equals(3));
      expect(TessPageSegMode.psmSingleLine.value, equals(7));
      expect(TessPageSegMode.psmRawLine.value, equals(13));
    });

    test('fromValue returns correct enum', () {
      expect(TessPageSegMode.fromValue(7), equals(TessPageSegMode.psmSingleLine));
      expect(TessPageSegMode.fromValue(99), equals(TessPageSegMode.psmAuto));
    });
  });

  group('TessPageIteratorLevel', () {
    test('values match C API constants', () {
      expect(TessPageIteratorLevel.rilBlock.value, equals(0));
      expect(TessPageIteratorLevel.rilPara.value, equals(1));
      expect(TessPageIteratorLevel.rilTextline.value, equals(2));
      expect(TessPageIteratorLevel.rilWord.value, equals(3));
      expect(TessPageIteratorLevel.rilSymbol.value, equals(4));
    });
  });

  group('OcrResult', () {
    test('isEmpty returns true for empty text', () {
      const result = OcrResult(
        text: '',
        meanConfidence: 0,
        wordConfidences: [],
        words: [],
        lines: [],
        paragraphs: [],
        pageSegMode: TessPageSegMode.psmAuto,
        engineMode: TessOcrEngineMode.oemDefault,
        language: 'eng',
      );
      expect(result.isEmpty, isTrue);
      expect(result.isNotEmpty, isFalse);
    });

    test('isNotEmpty returns true for non-empty text', () {
      const result = OcrResult(
        text: 'Hello',
        meanConfidence: 95,
        wordConfidences: [95],
        words: [],
        lines: [],
        paragraphs: [],
        pageSegMode: TessPageSegMode.psmAuto,
        engineMode: TessOcrEngineMode.oemDefault,
        language: 'eng',
      );
      expect(result.isEmpty, isFalse);
      expect(result.isNotEmpty, isTrue);
    });
  });

  group('OcrWord', () {
    test('width and height are computed correctly', () {
      const word = OcrWord(
        text: 'test',
        left: 10,
        top: 20,
        right: 50,
        bottom: 40,
        confidence: 95.0,
      );
      expect(word.width, equals(40));
      expect(word.height, equals(20));
    });
  });

  group('TessPolyBlockType', () {
    test('all values match C API constants', () {
      expect(TessPolyBlockType.ptUnknown.value, equals(0));
      expect(TessPolyBlockType.ptFlowingText.value, equals(1));
      expect(TessPolyBlockType.ptEquation.value, equals(4));
      expect(TessPolyBlockType.ptTable.value, equals(6));
      expect(TessPolyBlockType.ptCount.value, equals(15));
    });
  });

  group('TessLanguage', () {
    test('Chinese language codes are correct', () {
      expect(TessLanguage.chineseSimplified, equals('chi_sim'));
      expect(TessLanguage.chineseTraditional, equals('chi_tra'));
      expect(TessLanguage.chineseSimplifiedVert, equals('chi_sim_vert'));
      expect(TessLanguage.chineseTraditionalVert, equals('chi_tra_vert'));
    });

    test('Chinese combined language codes', () {
      expect(TessLanguage.chineseSimplifiedEnglish, equals('chi_sim+eng'));
      expect(TessLanguage.chineseTraditionalEnglish, equals('chi_tra+eng'));
    });

    test('isChinese detects Chinese language codes', () {
      expect(TessLanguage.isChinese('chi_sim'), isTrue);
      expect(TessLanguage.isChinese('chi_tra'), isTrue);
      expect(TessLanguage.isChinese('chi_sim+eng'), isTrue);
      expect(TessLanguage.isChinese('eng'), isFalse);
      expect(TessLanguage.isChinese('jpn'), isFalse);
    });

    test('isVertical detects vertical text codes', () {
      expect(TessLanguage.isVertical('chi_sim_vert'), isTrue);
      expect(TessLanguage.isVertical('chi_tra_vert'), isTrue);
      expect(TessLanguage.isVertical('jpn_vert'), isTrue);
      expect(TessLanguage.isVertical('chi_sim'), isFalse);
      expect(TessLanguage.isVertical('chi_sim_vert+eng'), isTrue);
    });

    test('displayName returns correct names', () {
      expect(TessLanguage.displayName('chi_sim'), equals('简体中文'));
      expect(TessLanguage.displayName('chi_tra'), equals('繁體中文'));
      expect(TessLanguage.displayName('eng'), equals('English'));
      expect(TessLanguage.displayName('chi_sim+eng'), equals('简体中文 + English'));
    });

    test('chineseVariants contains all Chinese codes', () {
      expect(TessLanguage.chineseVariants, contains('chi_sim'));
      expect(TessLanguage.chineseVariants, contains('chi_tra'));
      expect(TessLanguage.chineseVariants, contains('chi_sim_vert'));
      expect(TessLanguage.chineseVariants, contains('chi_tra_vert'));
      expect(TessLanguage.chineseVariants.length, equals(4));
    });
  });

  group('TessdataRepo', () {
    test('repo names are correct', () {
      expect(TessdataRepo.best.name, equals('tessdata_best'));
      expect(TessdataRepo.fast.name, equals('tessdata_fast'));
      expect(TessdataRepo.standard.name, equals('tessdata'));
    });
  });
}
