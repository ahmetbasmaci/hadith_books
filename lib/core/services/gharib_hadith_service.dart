import 'package:flutter/foundation.dart';

import '../../features/search/data/datasources/search_database_manager.dart';
import '../utils/resources/app_extentions.dart';

class GharibWordEntry {
  final String wordNorm;
  final String displayWord;
  final String meaningAr;
  final String meaningEn;

  const GharibWordEntry({
    required this.wordNorm,
    required this.displayWord,
    required this.meaningAr,
    required this.meaningEn,
  });
}

abstract class IGharibHadithService {
  Future<void> ensureLoaded();
  GharibWordEntry? lookupWord(String rawToken);
  bool get isLoaded;
  int get count;
}

/// Offline SQLite-backed Gharib al-Hadith lexicon (`gharib_words` table).
/// Compact memory footprint (~35 KB) for instant zero-jank span lookup while reading.
class GharibHadithService implements IGharibHadithService {
  final ISearchDatabaseManager _databaseManager;
  Map<String, GharibWordEntry> _entries = const {};
  Future<void>? _loadFuture;
  bool _loaded = false;

  static final RegExp _edgePunct = RegExp(r'^[^\u0621-\u064A]+|[^\u0621-\u064A]+$');

  GharibHadithService(this._databaseManager);

  @override
  bool get isLoaded => _loaded;

  @override
  int get count => _entries.length;

  @visibleForTesting
  void loadFromEntries(Iterable<GharibWordEntry> items) {
    _entries = {for (final e in items) e.wordNorm: e};
    _loaded = true;
  }

  @override
  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loadFuture ??= _loadFromDb();
    try {
      await _loadFuture;
    } catch (_) {
      _loadFuture = null;
    }
  }

  Future<void> _loadFromDb() async {
    try {
      final db = await _databaseManager.database;
      final rows = await db.query(
        'gharib_words',
        columns: ['word_norm', 'display_word', 'meaning_ar', 'meaning_en'],
      );
      final map = <String, GharibWordEntry>{};
      for (final row in rows) {
        final norm = (row['word_norm'] as String?) ?? '';
        if (norm.isEmpty) continue;
        map[norm] = GharibWordEntry(
          wordNorm: norm,
          displayWord: (row['display_word'] as String?) ?? norm,
          meaningAr: (row['meaning_ar'] as String?) ?? '',
          meaningEn: (row['meaning_en'] as String?) ?? '',
        );
      }
      _entries = map;
      _loaded = true;
    } catch (_) {
      _entries = const {};
      _loaded = true;
    }
  }

  @override
  GharibWordEntry? lookupWord(String rawToken) {
    if (!_loaded || _entries.isEmpty || rawToken.length < 3) return null;

    final cleaned = rawToken.replaceAll(_edgePunct, '');
    if (cleaned.length < 3) return null;

    final norm = cleaned.normalizeArabicForSearch;
    if (norm.length < 3 || norm.contains(' ')) return null;

    final direct = _entries[norm];
    if (direct != null) return direct;

    // Strip common attached Arabic proclitics (و / ف / ب / ل / ك) and definite article (ال)
    String candidate = norm;
    if (candidate.startsWith('وال') || candidate.startsWith('فال') || candidate.startsWith('بال') || candidate.startsWith('كال')) {
      if (candidate.length >= 6) {
        final sub = _entries[candidate.substring(3)];
        if (sub != null) return sub;
      }
    }
    if (candidate.startsWith('لل') && candidate.length >= 5) {
      final sub = _entries[candidate.substring(2)];
      if (sub != null) return sub;
    }
    if (candidate.startsWith('ال') && candidate.length >= 5) {
      final sub = _entries[candidate.substring(2)];
      if (sub != null) return sub;
    }
    if ((candidate.startsWith('و') || candidate.startsWith('ف') || candidate.startsWith('ب') || candidate.startsWith('ل')) &&
        candidate.length >= 4) {
      final sub = _entries[candidate.substring(1)];
      if (sub != null) return sub;
    }

    return null;
  }
}
