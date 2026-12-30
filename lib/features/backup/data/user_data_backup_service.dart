import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../core/core.dart';

class BackupPreview {
  final int version;
  final int foldersCount;
  final int favoritesCount;
  final int notesCount;
  final Map<String, dynamic> rawMap;

  const BackupPreview({
    required this.version,
    required this.foldersCount,
    required this.favoritesCount,
    required this.notesCount,
    required this.rawMap,
  });
}

class UserDataBackupService {
  final IDatabaseManager _db;

  UserDataBackupService(this._db);

  static const int currentBackupVersion = 1;

  Future<String> buildBackupJson() async {
    final folders = await _db.rawQuery(
      'SELECT * FROM ${FavoriteFolderTable.tableName} ORDER BY ${FavoriteFolderTable.id} ASC',
    );
    final favorites = await _db.rawQuery(
      'SELECT * FROM ${HadithFavoriteTable.tableName} ORDER BY ${HadithFavoriteTable.id} ASC',
    );
    final notes = await _db.rawQuery(
      'SELECT * FROM ${HadithNoteTable.tableName} ORDER BY ${HadithNoteTable.updatedAt} DESC',
    );

    final payload = <String, dynamic>{
      'app': 'hadith_encyclopedia',
      'version': currentBackupVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'folders': folders,
      'favorites': favorites,
      'notes': notes,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  Future<File> writeBackupTempFile() async {
    final jsonStr = await buildBackupJson();
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first;
    final file = File('${dir.path}/hadith_encyclopedia_backup_$stamp.json');
    await file.writeAsString(jsonStr, flush: true);
    return file;
  }

  BackupPreview parseAndPreview(String rawJson) {
    final decoded = jsonDecode(rawJson.trim());
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object');
    }
    final folders = decoded['folders'];
    final favorites = decoded['favorites'];
    final notes = decoded['notes'];
    if (folders is! List || favorites is! List || notes is! List) {
      throw const FormatException('Backup missing required lists');
    }
    final version = (decoded['version'] as num?)?.toInt() ?? 1;
    return BackupPreview(
      version: version,
      foldersCount: folders.length,
      favoritesCount: favorites.length,
      notesCount: notes.length,
      rawMap: decoded,
    );
  }

  Future<void> mergeBackup(BackupPreview preview) async {
    final existingFolders = await _db.rawQuery('SELECT * FROM ${FavoriteFolderTable.tableName}');
    final nameToFolderId = <String, int>{
      for (final row in existingFolders)
        ((row[FavoriteFolderTable.name] as String?) ?? '').trim():
            (row[FavoriteFolderTable.id] as num?)?.toInt() ?? FavoriteFolderTable.defaultFolderId,
    };
    final oldToNewFolderId = <int, int>{
      FavoriteFolderTable.defaultFolderId: FavoriteFolderTable.defaultFolderId,
    };

    for (final raw in (preview.rawMap['folders'] as List)) {
      if (raw is! Map) continue;
      final oldId = (raw['id'] as num?)?.toInt() ?? FavoriteFolderTable.defaultFolderId;
      final name = ((raw['name'] as String?) ?? '').trim();
      final colorHex = ((raw['colorHex'] as String?) ?? FavoriteFolderTable.defaultFolderColorHex).trim();
      if (oldId == FavoriteFolderTable.defaultFolderId || name.isEmpty) {
        oldToNewFolderId[oldId] = FavoriteFolderTable.defaultFolderId;
        continue;
      }
      final existingId = nameToFolderId[name];
      if (existingId != null) {
        oldToNewFolderId[oldId] = existingId;
      } else {
        final newId = await _db.insert(
          tableName: FavoriteFolderTable.tableName,
          values: {
            FavoriteFolderTable.name: name,
            FavoriteFolderTable.colorHex: colorHex,
            FavoriteFolderTable.createdAt: (raw['createdAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
          },
        );
        nameToFolderId[name] = newId;
        oldToNewFolderId[oldId] = newId;
      }
    }

    for (final raw in (preview.rawMap['favorites'] as List)) {
      if (raw is! Map) continue;
      final bookId = (raw['bookId'] as num?)?.toInt();
      final hadithId = (raw['hadithId'] as num?)?.toInt();
      if (bookId == null || hadithId == null) continue;
      final existing = await _db.getRowById(
        tableName: HadithFavoriteTable.tableName,
        hadithId: hadithId,
        bookId: bookId,
      );
      if (existing != null) continue;
      final oldFolderId = (raw['folderId'] as num?)?.toInt() ?? FavoriteFolderTable.defaultFolderId;
      await _db.insert(
        tableName: HadithFavoriteTable.tableName,
        values: {
          HadithFavoriteTable.hadithId: hadithId,
          HadithFavoriteTable.chapterId: (raw['chapterId'] as num?)?.toInt() ?? 0,
          HadithFavoriteTable.bookId: bookId,
          HadithFavoriteTable.arabic: (raw['arabic'] as String?) ?? '',
          HadithFavoriteTable.english: raw['english']?.toString() ?? '',
          HadithFavoriteTable.folderId: oldToNewFolderId[oldFolderId] ?? FavoriteFolderTable.defaultFolderId,
        },
      );
    }

    for (final raw in (preview.rawMap['notes'] as List)) {
      if (raw is! Map) continue;
      final bookId = (raw['bookId'] as num?)?.toInt();
      final hadithId = (raw['hadithId'] as num?)?.toInt();
      final text = ((raw['noteText'] as String?) ?? '').trim();
      if (bookId == null || hadithId == null || text.isEmpty) continue;
      final incomingTs = (raw['updatedAt'] as num?)?.toInt() ?? 0;
      await _db.insert(
        tableName: HadithNoteTable.tableName,
        values: {
          HadithNoteTable.bookId: bookId,
          HadithNoteTable.hadithId: hadithId,
          HadithNoteTable.noteText: text,
          HadithNoteTable.updatedAt: incomingTs > 0 ? incomingTs : DateTime.now().millisecondsSinceEpoch,
        },
      );
    }
  }

  Future<String?> buildStudyNotesDocument({required bool isArabic}) async {
    final notes = await _db.rawQuery(
      'SELECT * FROM ${HadithNoteTable.tableName} ORDER BY ${HadithNoteTable.bookId} ASC, ${HadithNoteTable.hadithId} ASC',
    );
    if (notes.isEmpty) return null;

    final buf = StringBuffer();
    buf.writeln(BackupStrings.studyDocHeader(isArabic));
    buf.writeln('=' * 36);
    buf.writeln();

    for (int i = 0; i < notes.length; i++) {
      final row = notes[i];
      final bId = (row[HadithNoteTable.bookId] as num?)?.toInt() ?? 0;
      final hId = (row[HadithNoteTable.hadithId] as num?)?.toInt() ?? 0;
      final text = ((row[HadithNoteTable.noteText] as String?) ?? '').trim();
      if (text.isEmpty) continue;
      final bookEnum = HadithBooksEnum.fromBookId(bId);
      final bookName = bookEnum?.bookName ?? '#$bId';
      buf.writeln('${i + 1}. $bookName • #$hId');
      buf.writeln(text);
      buf.writeln();
    }
    return buf.toString().trim();
  }
}
