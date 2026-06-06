import 'package:flutter_test/flutter_test.dart';
import 'package:tesseract_ocr/tesseract_ocr.dart';

void main() {
  group('ChineseOcr', () {
    test('languageCode builds correctly for simplified Chinese', () {
      final ocr = ChineseOcr(simplified: true, includeEnglish: false);
      expect(ocr.languageCode, equals('chi_sim'));
    });

    test('languageCode builds correctly for traditional Chinese + English', () {
      final ocr = ChineseOcr(simplified: false, includeEnglish: true);
      expect(ocr.languageCode, equals('chi_tra+eng'));
    });

    test('languageCode builds correctly for vertical simplified', () {
      final ocr = ChineseOcr(simplified: true, vertical: true, includeEnglish: false);
      expect(ocr.languageCode, equals('chi_sim_vert'));
    });

    test('languageCode builds correctly for vertical traditional + English', () {
      final ocr = ChineseOcr(simplified: false, vertical: true, includeEnglish: true);
      expect(ocr.languageCode, equals('chi_tra_vert+eng'));
    });

    test('isDisposed is true before init', () {
      final ocr = ChineseOcr();
      expect(ocr.isDisposed, isFalse); // Not disposed, just not initialized
      expect(ocr.isInitialized, isFalse);
    });

    test('dispose can be called without init', () {
      final ocr = ChineseOcr();
      ocr.dispose(); // Should not throw
      expect(ocr.isDisposed, isTrue);
    });
  });
}
