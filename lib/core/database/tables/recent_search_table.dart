/// Stores recent user search queries locally for quick re-access.
class RecentSearchTable {
  static const String tableName = 'RecentSearches';

  static const String query = 'query';
  static const String searchedAt = 'searchedAt';

  static String get onCreateString => '''
    CREATE TABLE IF NOT EXISTS $tableName (
      $query TEXT PRIMARY KEY,
      $searchedAt INTEGER NOT NULL
    )
  ''';
}
