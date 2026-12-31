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
  List<GharibWordEntry> extractEntries(String text);
  ValueListenable<bool> get loadedListenable;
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
  final ValueNotifier<bool> _loadedNotifier = ValueNotifier<bool>(false);

  static final RegExp _edgePunct = RegExp(r'^[^\u0621-\u064A]+|[^\u0621-\u064A]+$');
  static final RegExp _diacritics = RegExp(
    r'[\u0610-\u061A\u0640\u064B-\u065F\u0670\u06D6-\u06ED\u200B-\u200F\u202A-\u202E\u2066-\u2069]',
  );
  static final RegExp _whitespace = RegExp(r'\s+');

  /// Two-letter entries that collide with common particles/pronouns unless definite (`ال`).
  static const Set<String> _requireAlWhenShort = {
    'بر',
    'خف',
    'شح',
    'شق',
    'غش',
    'غم',
    'مد',
    'هم',
  };

  /// Three-letter homographs that collide with common verbs/nouns unless prefixed by `ال`/`لل`.
  static const Set<String> _requireDefiniteOrNonPronoun = {
    'برد',
    'بشر',
    'حزن',
    'ملا',
    'وقف',
    'بعث',
    'نصب',
    'هدي',
    'وعد',
    'عجب',
    'حجر',
    'مره',
    'سنه',
  };

  GharibHadithService(this._databaseManager);

  @override
  ValueListenable<bool> get loadedListenable => _loadedNotifier;

  @override
  bool get isLoaded => _loaded;

  @override
  int get count => _entries.length;

  @visibleForTesting
  void loadFromEntries(Iterable<GharibWordEntry> items) {
    _entries = {for (final e in items) e.wordNorm: e};
    _loaded = true;
    _loadedNotifier.value = true;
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
      if (map.isNotEmpty) {
        _entries = map;
        _loaded = true;
        _loadedNotifier.value = true;
      } else {
        _loadFuture = null;
      }
    } catch (_) {
      // Allow retrying later once the database finishes extraction/opening.
      _loadFuture = null;
    }
  }

  /// Rejects pronoun-suffixed forms ending in `ه` (e.g. `قَبْلَهُ`, `بَيْنَهُ`, `سَتَرَهُ`)
  /// when the lexicon entry actually ends with Ta Marbuta `ة` (`قِبْلَة`, `بَيِّنَة`, `سُتْرَة`).
  bool _matchesTaMarbutaGuard(String cleanedRaw, GharibWordEntry entry) {
    final entryPlain = entry.displayWord.replaceAll(_diacritics, '');
    if (!entryPlain.endsWith('ة')) return true;
    final rawPlain = cleanedRaw.replaceAll(_diacritics, '');
    return rawPlain.contains('ة');
  }

  @override
  GharibWordEntry? lookupWord(String rawToken) {
    if (!_loaded || _entries.isEmpty || rawToken.length < 3) return null;

    final cleaned = rawToken.replaceAll(_edgePunct, '');
    if (cleaned.length < 3) return null;

    final norm = cleaned.normalizeArabicForSearch;
    if (norm.length < 2 || norm.contains(' ')) return null;

    // 1. Definite article with proclitic: وال / فال / بال / كال
    if (norm.startsWith('وال') ||
        norm.startsWith('فال') ||
        norm.startsWith('بال') ||
        norm.startsWith('كال')) {
      if (norm.length >= 5) {
        final key = norm.substring(3);
        if (key.length >= 2) {
          final sub = _entries[key];
          if (sub != null && _matchesTaMarbutaGuard(cleaned, sub)) return sub;
        }
      }
    }

    // 2. Definite article / prefixed lam-lam: ال / لل
    if (norm.startsWith('لل') || norm.startsWith('ال')) {
      if (norm.length >= 4) {
        final key = norm.substring(2);
        if (key.length >= 2) {
          final sub = _entries[key];
          if (sub != null && _matchesTaMarbutaGuard(cleaned, sub)) return sub;
        }
      }
    }

    // 3. Direct bare match (no `ال`) — block ambiguous short/homograph particles & pronouns
    if (norm.length >= 3 &&
        !_requireAlWhenShort.contains(norm) &&
        !_requireDefiniteOrNonPronoun.contains(norm)) {
      final direct = _entries[norm];
      if (direct != null && _matchesTaMarbutaGuard(cleaned, direct)) return direct;
    }

    // 4. Single proclitic without `ال`: و / ف / ب / ل
    if ((norm.startsWith('و') ||
            norm.startsWith('ف') ||
            norm.startsWith('ب') ||
            norm.startsWith('ل')) &&
        norm.length >= 4) {
      final key = norm.substring(1);
      if (key.length >= 3 &&
          !_requireAlWhenShort.contains(key) &&
          !_requireDefiniteOrNonPronoun.contains(key)) {
        final sub = _entries[key];
        if (sub != null && _matchesTaMarbutaGuard(cleaned, sub)) return sub;
      }
    }

    return null;
  }

  @override
  List<GharibWordEntry> extractEntries(String text) {
    if (!_loaded || _entries.isEmpty || text.isEmpty) return const [];
    final seen = <String>{};
    final result = <GharibWordEntry>[];
    for (final token in text.split(_whitespace)) {
      if (token.length < 3) continue;
      final entry = lookupWord(token);
      if (entry != null && seen.add(entry.wordNorm)) {
        result.add(entry);
      }
    }
    return result;
  }
}
