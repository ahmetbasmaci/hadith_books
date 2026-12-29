class FavoriteFolderTable {
  static const String tableName = 'FavoriteFolders';

  static const String id = 'id';
  static const String name = 'name';
  static const String colorHex = 'colorHex';
  static const String createdAt = 'createdAt';

  static const int defaultFolderId = 1;
  static const String defaultFolderName = 'عام';
  static const String defaultFolderColorHex = '#4C6B32';

  static String get onCreateString => '''
    CREATE TABLE IF NOT EXISTS $tableName (
      $id INTEGER PRIMARY KEY AUTOINCREMENT,
      $name TEXT NOT NULL,
      $colorHex TEXT NOT NULL,
      $createdAt INTEGER NOT NULL
    )
  ''';

  static String get seedDefaultSql => '''
    INSERT OR IGNORE INTO $tableName ($id, $name, $colorHex, $createdAt)
    VALUES ($defaultFolderId, '$defaultFolderName', '$defaultFolderColorHex', 0)
  ''';
}
