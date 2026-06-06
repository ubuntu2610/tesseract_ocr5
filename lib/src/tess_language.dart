/// Common Tesseract language code constants.
///
/// Use these when calling [TesseractEngine.init] or [TessdataManager.initTessdata]
/// to avoid typos in language codes.
///
/// For multi-language OCR, join codes with '+':
/// ```dart
/// engine.init(language: '${TessLanguage.chineseSimplified}+${TessLanguage.english}');
/// ```
class TessLanguage {
  TessLanguage._();

  // --- Chinese ---
  static const String chineseSimplified = 'chi_sim';
  static const String chineseTraditional = 'chi_tra';
  static const String chineseSimplifiedVert = 'chi_sim_vert';
  static const String chineseTraditionalVert = 'chi_tra_vert';

  // --- English ---
  static const String english = 'eng';

  // --- Japanese ---
  static const String japanese = 'jpn';
  static const String japaneseVert = 'jpn_vert';

  // --- Korean ---
  static const String korean = 'kor';
  static const String koreanVert = 'kor_vert';

  // --- European ---
  static const String french = 'fra';
  static const String german = 'deu';
  static const String spanish = 'spa';
  static const String italian = 'ita';
  static const String portuguese = 'por';
  static const String russian = 'rus';
  static const String dutch = 'nld';
  static const String polish = 'pol';

  // --- Southeast Asian ---
  static const String thai = 'tha';
  static const String vietnamese = 'vie';
  static const String hindi = 'hin';

  // --- Arabic ---
  static const String arabic = 'ara';

  /// All Chinese language variants.
  static const List<String> chineseVariants = [
    chineseSimplified,
    chineseTraditional,
    chineseSimplifiedVert,
    chineseTraditionalVert,
  ];

  /// Common Chinese + English combination for mixed-language documents.
  static const String chineseSimplifiedEnglish = '$chineseSimplified+$english';
  static const String chineseTraditionalEnglish = '$chineseTraditional+$english';

  /// Friendly display name for a language code.
  static String displayName(String code) {
    const names = <String, String>{
      'chi_sim': '简体中文',
      'chi_tra': '繁體中文',
      'chi_sim_vert': '简体中文(竖排)',
      'chi_tra_vert': '繁體中文(豎排)',
      'eng': 'English',
      'jpn': '日本語',
      'jpn_vert': '日本語(縦書き)',
      'kor': '한국어',
      'kor_vert': '한국어(세로쓰기)',
      'fra': 'Français',
      'deu': 'Deutsch',
      'spa': 'Español',
      'ita': 'Italiano',
      'por': 'Português',
      'rus': 'Русский',
      'nld': 'Nederlands',
      'pol': 'Polski',
      'tha': 'ไทย',
      'vie': 'Tiếng Việt',
      'hin': 'हिन्दी',
      'ara': 'العربية',
    };

    // Handle multi-language codes like "chi_sim+eng"
    if (code.contains('+')) {
      return code.split('+').map(displayName).join(' + ');
    }

    return names[code] ?? code;
  }

  /// Whether the language code involves Chinese.
  static bool isChinese(String code) {
    final parts = code.split('+');
    return parts.any((part) => part.startsWith('chi_'));
  }

  /// Whether the language code includes vertical text.
  static bool isVertical(String code) {
    final parts = code.split('+');
    return parts.any((part) => part.endsWith('_vert'));
  }
}
