import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/core.dart';

Uint8List _decompressGzip(Uint8List compressedBytes) {
  return Uint8List.fromList(gzip.decode(compressedBytes));
}

abstract class ISearchDatabaseManager {
  Future<Database> get database;
  Future<void> ensureInitialized();
  Future<void> close();
}

/// Manages the single unified read-only SQLite content database (`hadith_search.db`).
/// Stored inside `ApplicationSupportDirectory` (outside backed-up `databases/` dir)
/// so cloud backups stay tiny and strictly reserved for user data (`hadith_book.db`).
class SearchDatabaseManager implements ISearchDatabaseManager {
  final ILocalStorage _localStorage;
  Database? _db;
  Future<Database>? _openFuture;

  SearchDatabaseManager(this._localStorage);

  @override
  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _openFuture ??= _initDatabase();
    try {
      _db = await _openFuture!;
      return _db!;
    } catch (_) {
      _openFuture = null;
      rethrow;
    }
  }

  @override
  Future<void> ensureInitialized() async {
    await database;
  }

  Future<void> _cleanupLegacyDbIfPresent(String newDbPath) async {
    try {
      final legacyDir = await getDatabasesPath();
      final legacyPath = p.join(legacyDir, AppJsonPaths.searchDatabaseFileName);
      if (legacyPath != newDbPath) {
        final legacyFile = File(legacyPath);
        if (await legacyFile.exists()) {
          await legacyFile.delete();
        }
      }
    } catch (_) {
      // Safe best-effort cleanup
    }
  }

  Future<Database> _initDatabase() async {
    final supportDir = await getApplicationSupportDirectory();
    final dbPath = p.join(supportDir.path, 'content', AppJsonPaths.searchDatabaseFileName);
    await _cleanupLegacyDbIfPresent(dbPath);

    final savedVersion = _localStorage.read<int>(AppStorageKeys.searchDbVersion) ?? 0;
    final dbFile = File(dbPath);
    final needsExtract = !await dbFile.exists() || savedVersion < AppJsonPaths.searchDatabaseSchemaVersion;

    if (needsExtract) {
      await _extractDatabaseAsset(dbPath);
      await _localStorage.write(AppStorageKeys.searchDbVersion, AppJsonPaths.searchDatabaseSchemaVersion);
    }

    final db = await openDatabase(dbPath, readOnly: true);

    try {
      final rows = await db.query(
        'meta',
        columns: ['value'],
        where: 'key = ?',
        whereArgs: ['schema_version'],
        limit: 1,
      );
      final internalVersion = rows.isNotEmpty ? int.tryParse(rows.first['value'] as String? ?? '') ?? 0 : 0;
      if (internalVersion < AppJsonPaths.searchDatabaseSchemaVersion) {
        await db.close();
        await _extractDatabaseAsset(dbPath);
        await _localStorage.write(AppStorageKeys.searchDbVersion, AppJsonPaths.searchDatabaseSchemaVersion);
        return openDatabase(dbPath, readOnly: true);
      }
    } catch (e) {
      PrinterHelper.printError('Content DB meta check failed, re-extracting: $e');
      await db.close();
      await _extractDatabaseAsset(dbPath);
      await _localStorage.write(AppStorageKeys.searchDbVersion, AppJsonPaths.searchDatabaseSchemaVersion);
      return openDatabase(dbPath, readOnly: true);
    }

    return db;
  }

  Future<void> _extractDatabaseAsset(String targetPath) async {
    final start = PrinterHelper.printStartTimer('extractContentDbV3');
    final byteData = await rootBundle.load(AppJsonPaths.searchDatabaseAsset);
    final compressed = byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes);
    final decompressed = await compute(_decompressGzip, compressed);

    final targetFile = File(targetPath);
    await targetFile.parent.create(recursive: true);

    final tempPath = '$targetPath.tmp';
    final tempFile = File(tempPath);
    await tempFile.writeAsBytes(decompressed, flush: true);

    if (await targetFile.exists()) {
      await targetFile.delete();
    }
    await tempFile.rename(targetPath);
    PrinterHelper.printEndTimer('extractContentDbV3', start);
  }

  @override
  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
      _openFuture = null;
    }
  }
}
