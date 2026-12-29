class HadithNoteTable {
  static const String tableName = 'HadithNotes';

  static const String bookId = 'bookId';
  static const String hadithId = 'hadithId';
  static const String noteText = 'noteText';
  static const String updatedAt = 'updatedAt';

  static String get onCreateString => '''
    CREATE TABLE IF NOT EXISTS $tableName (
      $bookId INTEGER NOT NULL,
      $hadithId INTEGER NOT NULL,
      $noteText TEXT NOT NULL,
      $updatedAt INTEGER NOT NULL,
      PRIMARY KEY ($bookId, $hadithId)
    )
  ''';
}
