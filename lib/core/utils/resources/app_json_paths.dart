/// Single source of truth for the bundled SQLite content database asset.
/// All legacy JSON/JSON.gz book, author, bab, and grading assets have been removed.
class AppJsonPaths {
  AppJsonPaths._();

  static const String _basePath = 'assets/database/';
  static const String searchDatabaseAsset = '${_basePath}hadith_search.db.gz';
  static const String searchDatabaseFileName = 'hadith_search.db';
  static const int searchDatabaseSchemaVersion = 3;
}
