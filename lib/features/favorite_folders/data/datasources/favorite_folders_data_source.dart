import '../../../../core/database/i_database_manager.dart';
import '../../../../core/database/tables/favorite_folder_table.dart';
import '../../../../core/database/tables/hadith_favorite_table.dart';
import '../../domain/entities/favorite_folder_entity.dart';

abstract class IFavoriteFoldersDataSource {
  Future<List<FavoriteFolderEntity>> getFolders();
  Future<Map<String, int>> getHadithFolderMap();
  Future<int> createFolder(String name, String colorHex);
  Future<void> renameFolder(int id, String newName);
  Future<void> deleteFolder(int id);
  Future<void> assignHadithToFolder(int bookId, int hadithId, int folderId);
}

class FavoriteFoldersDataSource implements IFavoriteFoldersDataSource {
  final IDatabaseManager _db;

  FavoriteFoldersDataSource(this._db);

  static String keyOf(int bookId, int hadithId) => '${bookId}_$hadithId';

  @override
  Future<List<FavoriteFolderEntity>> getFolders() async {
    final folderRows = await _db.rawQuery(
      'SELECT * FROM ${FavoriteFolderTable.tableName} ORDER BY ${FavoriteFolderTable.id} ASC',
    );
    final countRows = await _db.rawQuery(
      'SELECT ${HadithFavoriteTable.folderId} AS fid, COUNT(*) AS cnt '
      'FROM ${HadithFavoriteTable.tableName} '
      'GROUP BY ${HadithFavoriteTable.folderId}',
    );
    final counts = <int, int>{};
    for (final row in countRows) {
      final fid = (row['fid'] as num?)?.toInt() ?? FavoriteFolderTable.defaultFolderId;
      final cnt = (row['cnt'] as num?)?.toInt() ?? 0;
      counts[fid] = cnt;
    }

    return folderRows.map((row) {
      final id = (row[FavoriteFolderTable.id] as num?)?.toInt() ?? FavoriteFolderTable.defaultFolderId;
      return FavoriteFolderEntity(
        id: id,
        name: (row[FavoriteFolderTable.name] as String?) ?? FavoriteFolderTable.defaultFolderName,
        colorHex: (row[FavoriteFolderTable.colorHex] as String?) ?? FavoriteFolderTable.defaultFolderColorHex,
        count: counts[id] ?? 0,
      );
    }).toList();
  }

  @override
  Future<Map<String, int>> getHadithFolderMap() async {
    final rows = await _db.rawQuery(
      'SELECT ${HadithFavoriteTable.bookId}, ${HadithFavoriteTable.hadithId}, ${HadithFavoriteTable.folderId} '
      'FROM ${HadithFavoriteTable.tableName}',
    );
    final map = <String, int>{};
    for (final row in rows) {
      final b = (row[HadithFavoriteTable.bookId] as num?)?.toInt();
      final h = (row[HadithFavoriteTable.hadithId] as num?)?.toInt();
      final f = (row[HadithFavoriteTable.folderId] as num?)?.toInt() ?? FavoriteFolderTable.defaultFolderId;
      if (b != null && h != null) {
        map[keyOf(b, h)] = f;
      }
    }
    return map;
  }

  @override
  Future<int> createFolder(String name, String colorHex) async {
    return _db.insert(
      tableName: FavoriteFolderTable.tableName,
      values: {
        FavoriteFolderTable.name: name.trim(),
        FavoriteFolderTable.colorHex: colorHex,
        FavoriteFolderTable.createdAt: DateTime.now().millisecondsSinceEpoch,
      },
    );
  }

  @override
  Future<void> renameFolder(int id, String newName) async {
    await _db.updateWhere(
      tableName: FavoriteFolderTable.tableName,
      values: {FavoriteFolderTable.name: newName.trim()},
      where: '${FavoriteFolderTable.id} = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> deleteFolder(int id) async {
    if (id == FavoriteFolderTable.defaultFolderId) return;
    await _db.updateWhere(
      tableName: HadithFavoriteTable.tableName,
      values: {HadithFavoriteTable.folderId: FavoriteFolderTable.defaultFolderId},
      where: '${HadithFavoriteTable.folderId} = ?',
      whereArgs: [id],
    );
    await _db.deleteWhere(
      tableName: FavoriteFolderTable.tableName,
      where: '${FavoriteFolderTable.id} = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> assignHadithToFolder(int bookId, int hadithId, int folderId) async {
    await _db.updateWhere(
      tableName: HadithFavoriteTable.tableName,
      values: {HadithFavoriteTable.folderId: folderId},
      where: '${HadithFavoriteTable.bookId} = ? AND ${HadithFavoriteTable.hadithId} = ?',
      whereArgs: [bookId, hadithId],
    );
  }
}
