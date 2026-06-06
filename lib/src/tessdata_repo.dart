/// Repository choices for traineddata download.
/// The `tessdata` repo contains the best/fast models (~10-30MB per language).
/// The `tessdata_best` repo has the most accurate models (~15-50MB).
/// The `tessdata_fast` repo has the fastest models (~1-10MB).
enum TessdataRepo {
  /// Best accuracy, slower. Recommended for Chinese/CJK.
  best('tessdata_best'),

  /// Fastest speed, lower accuracy. Good for mobile.
  fast('tessdata_fast'),

  /// Standard models (default). Good balance.
  standard('tessdata');

  const TessdataRepo(this.name);
  final String name;
}
