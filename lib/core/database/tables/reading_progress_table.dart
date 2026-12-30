/// Tracks actual unique hadiths read per book for accurate reading progress.
class ReadingProgressTable {
  static const String tableName = 'ReadingProgress';

  static const String bookId = 'bookId';
  static const String hadithId = 'hadithId';
  static const String readAt = 'readAt';

  static String get onCreateString => '''
    CREATE TABLE IF NOT EXISTS $tableName (
      $bookId INTEGER NOT NULL,
      $hadithId INTEGER NOT NULL,
      $readAt INTEGER NOT NULL,
      PRIMARY KEY ($bookId, $hadithId)
    )
  ''';
}
