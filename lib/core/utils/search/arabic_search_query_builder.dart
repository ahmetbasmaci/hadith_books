import '../resources/app_extentions.dart';

/// Holds ordered Arabic token expansion tiers for priority-ranked FTS4 search:
/// 1. [exactTerms] — the exact normalized token as typed.
/// 2. [procliticTerms] — the same word with attached Arabic proclitics (و/ب/ف/ك/ل)
///    and (when unlocked & unambiguous) its definite/indefinite form.
/// 3. [rootDerivativeTerms] — genuine Arabic morphological derivatives of the root
///    (never substring matches inside unrelated words).
class ArabicTokenExpansion {
  final List<String> exactTerms;
  final List<String> procliticTerms;
  final List<String> rootDerivativeTerms;

  const ArabicTokenExpansion({
    required this.exactTerms,
    required this.procliticTerms,
    required this.rootDerivativeTerms,
  });

  List<String> get exactAndProclitic => [...exactTerms, ...procliticTerms];
  List<String> get allTerms => [...exactTerms, ...procliticTerms, ...rootDerivativeTerms];
}

/// Centralized Arabic/English search query expansion and whole-word matching rules.
///
/// Key guarantees:
/// - Trailing whitespace locks the query to strict exact-word (+ attached proclitics) mode.
/// - Never produces substring matches inside unrelated words (e.g. "نسألهم" for "الهم").
/// - Guards against stripping "ال" when the remaining 2-letter stem is a high-frequency
///   Arabic pronoun/particle (e.g. "هم" = "they" when searching "الهم").
class ArabicSearchQueryBuilder {
  ArabicSearchQueryBuilder._();

  /// Words starting with "ال" where "ال" is part of the word itself, not the definite article.
  static const Set<String> _nonArticleAlWords = {
    'الله',
    'اللهم',
    'الذي',
    'التي',
    'الذين',
    'اللواتي',
    'اللائي',
    'اللذان',
    'اللتان',
    'الان',
    'اليوم',
    'اليه',
    'اليها',
    'اليهم',
    'اليك',
    'اليكم',
    'الينا',
    'الي',
  };

  /// Short Arabic pronouns, particles, and closed-class words that must never be
  /// emitted as standalone expanded stems/derivatives (would cause massive false positives).
  static const Set<String> _ambiguousShortWords = {
    'هم',
    'هما',
    'هن',
    'هو',
    'هي',
    'كم',
    'كما',
    'كن',
    'نا',
    'ها',
    'من',
    'ما',
    'لا',
    'في',
    'عن',
    'ان',
    'او',
    'ام',
    'اذ',
    'قد',
    'هل',
    'بل',
    'لم',
    'لن',
    'لو',
    'يا',
    'كل',
    'اي',
    'ذي',
    'ذو',
    'ذا',
    'به',
    'له',
    'بها',
    'لها',
    'بهم',
    'لهم',
    'بنا',
    'لنا',
  };

  /// Multi-letter Arabic proclitics ordered longest-first for safe stripping during highlighting.
  static const List<String> _procliticPrefixes = [
    'وبال',
    'فبال',
    'ولل',
    'فلل',
    'وال',
    'بال',
    'فال',
    'كال',
    'لل',
    'وب',
    'ول',
    'وك',
    'فب',
    'فل',
    'و',
    'ب',
    'ف',
    'ك',
    'ل',
  ];

  /// Returns `true` when the user typed a trailing space to lock exact-word matching
  /// (e.g. `"الهم "` matches `"الهم"` strictly without derivatives or prefix completion).
  static bool isWordLocked(String rawQuery) {
    if (rawQuery.trim().isEmpty) return false;
    return RegExp(r'[\s\u00A0]$').hasMatch(rawQuery);
  }

  /// Expands a single normalized Arabic token into priority-ordered tiers.
  ///
  /// When [exactOnly] is `true` (user pressed space after the word):
  /// - Tier 1: exact token (`الهم`).
  /// - Tier 2: exact token with attached Arabic proclitics (`والهم`, `بالهم`, `فالهم`, `كالهم`, `للهم`...).
  /// - Tier 3: empty (no morphological derivatives).
  static ArabicTokenExpansion expandArabicToken(
    String token, {
    required bool exactOnly,
  }) {
    final clean = token.trim();
    if (clean.isEmpty) {
      return const ArabicTokenExpansion(
        exactTerms: [],
        procliticTerms: [],
        rootDerivativeTerms: [],
      );
    }

    final exact = <String>[clean];
    final hasAl = clean.startsWith('ال') && clean.length >= 4 && !_nonArticleAlWords.contains(clean);
    final stem = hasAl ? clean.substring(2) : clean;

    final proclitics = <String>[];
    if (hasAl) {
      proclitics.addAll([
        'و$clean',
        'ب$clean',
        'ف$clean',
        'ك$clean',
        'وب$clean',
        'فب$clean',
        'لل$stem',
        'ولل$stem',
        'فلل$stem',
      ]);
      // Indefinite counterpart is safe when stem >= 3 letters and not an ambiguous particle.
      if (!exactOnly && stem.length >= 3 && !_ambiguousShortWords.contains(stem)) {
        proclitics.addAll([
          stem,
          'و$stem',
          'ب$stem',
          'ف$stem',
          'ل$stem',
          'ك$stem',
        ]);
      }
    } else {
      proclitics.addAll([
        'و$clean',
        'ب$clean',
        'ف$clean',
        'ل$clean',
        'ك$clean',
      ]);
      if (!exactOnly && !_nonArticleAlWords.contains(clean)) {
        proclitics.addAll([
          'ال$clean',
          'وال$clean',
          'بال$clean',
          'فال$clean',
          'كال$clean',
          'لل$clean',
        ]);
      }
    }

    final derivatives = <String>[];
    if (!exactOnly && stem.length >= 2 && !_nonArticleAlWords.contains(clean)) {
      if (stem.length == 2 && !_ambiguousShortWords.contains(stem) || (hasAl && stem.length == 2)) {
        // Geminate (مضعّف) 2-letter Arabic root like هم (ه-م-م), غم (غ-م-م), حق (ح-ق-ق), بر (ب-ر-ر).
        // Skip ambiguous standalone pronouns and skip 1-letter proclitics before 2-letter+ه
        // (e.g. "بهمه" = بهمة / "وهمه" = وهمه are different roots!).
        if (!_isPureParticle(stem)) {
          final c1 = stem[0];
          final c2 = stem[1];
          final candidates = <String>[
            '$stemه',
            '$stemها',
            '$stemك',
            '$stemكم',
            '$stemي',
            '$stemنا',
            '$c1$c2و$c2', // فعول: هموم، حقوق، غموم، شرور
            'ال$c1$c2و$c2', // الفعول: الهموم، الحقوق، الغموم
            'وال$c1$c2و$c2',
            'بال$c1$c2و$c2',
            'م$c1$c2و$c2', // مفعول: مهموم، مغموم، محبوب
            'الم$c1$c2و$c2',
            'ا$stemه', // أفعل: أهمه، أحبه، أضره
            'ا$stemهم',
            'ي$stemه', // يفعل: يهمه، يحبه، يضره
            'ي$stemهم',
          ];
          derivatives.addAll(candidates.where((w) => !_ambiguousShortWords.contains(w)));
        }
      } else if (stem.length >= 3) {
        if (stem.endsWith('ه')) {
          // Feminine noun ending in ة (normalized to ه): e.g. رحمه، صلاه، صدقه، توبه
          final base = stem.substring(0, stem.length - 1);
          if (base.length >= 2) {
            derivatives.addAll([
              '$baseته',
              '$baseتها',
              '$baseتهم',
              '$baseتك',
              '$baseتي',
              '$baseتنا',
              'و$baseته',
              'ب$baseته',
              'ل$baseته',
              '$baseات',
              'ال$baseات',
              'وال$baseات',
              'بال$baseات',
            ]);
            if (base.length == 3) {
              _addTrilateralRootPatterns(base, derivatives, includeBase: true);
            }
          }
        } else {
          derivatives.addAll([
            '$stemا',
            '$stemه',
            '$stemها',
            '$stemهم',
            '$stemك',
            '$stemكم',
            '$stemي',
            '$stemنا',
            'و$stemا',
            'ب$stemه',
            'ل$stemه',
            '$stemين',
            '$stemون',
            '$stemات',
            'ال$stemين',
            'ال$stemون',
            'ال$stemات',
          ]);
          if (stem.length == 3) {
            _addTrilateralRootPatterns(stem, derivatives, includeBase: false);
          }
        }
      }
    }

    // Deduplicate strictly across tiers so higher tiers always own their terms.
    final seen = <String>{...exact};
    final uniqueProclitics = <String>[];
    for (final w in proclitics) {
      if (w.isNotEmpty && seen.add(w)) uniqueProclitics.add(w);
    }
    final uniqueDerivatives = <String>[];
    for (final w in derivatives) {
      if (w.isNotEmpty && seen.add(w)) uniqueDerivatives.add(w);
    }

    return ArabicTokenExpansion(
      exactTerms: exact,
      procliticTerms: uniqueProclitics,
      rootDerivativeTerms: uniqueDerivatives,
    );
  }

  static void _addTrilateralRootPatterns(
    String root3,
    List<String> out, {
    required bool includeBase,
  }) {
    final c1 = root3[0];
    final c2 = root3[1];
    final c3 = root3[2];
    if (includeBase) {
      out.add(root3);
    }
    out.addAll([
      // فاعل / الفاعل / فاعلين / الفاعلين / فاعلون / الفاعلون
      '$c1ا$c2$c3',
      'ال$c1ا$c2$c3',
      '$c1ا$c2$c3ين',
      'ال$c1ا$c2$c3ين',
      '$c1ا$c2$c3ون',
      'ال$c1ا$c2$c3ون',
      // مفعول / المفعول
      'م$c1$c2و$c3',
      'الم$c1$c2و$c3',
      // مضارع / أمر
      'ي$root3',
      'ت$root3',
      'ن$root3',
      'ا$root3',
      'ا$root3وا',
      'ي$root3ون',
      'ت$root3ون',
      // فعول (جمع تكسير)
      '$c1$c2و$c3',
      'ال$c1$c2و$c3',
    ]);
  }

  static bool _isPureParticle(String stem) {
    const pureParticles = {
      'في',
      'من',
      'عن',
      'ان',
      'او',
      'ام',
      'اذ',
      'قد',
      'هل',
      'بل',
      'لم',
      'لن',
      'لو',
      'يا',
      'لا',
      'ما',
      'هو',
      'هي',
      'كل',
      'اي',
    };
    return pureParticles.contains(stem);
  }

  /// Strict whole-word matcher for search highlighting.
  ///
  /// - Never highlights arbitrary substrings inside unrelated words
  ///   (e.g. "نسألهم" or "أعمالهم" will NEVER match "الهم").
  /// - Supports Arabic attached proclitics (e.g. "والهم", "بالهم", "للهم" match "الهم").
  /// - Only performs prefix matching when a term explicitly ends with `*`
  ///   (emitted exclusively by the prefix-completion fallback tier for incomplete words).
  static bool matchesHighlightTerm({
    required String rawWord,
    required String normalizedTerm,
    required bool isArabic,
  }) {
    final normalizedWord = rawWord.normalizeForSearch(isArabic: isArabic);
    if (normalizedWord.isEmpty || normalizedTerm.isEmpty) return false;

    final isPrefixTerm = normalizedTerm.endsWith('*');
    final term = isPrefixTerm ? normalizedTerm.substring(0, normalizedTerm.length - 1) : normalizedTerm;
    if (term.isEmpty) return false;

    // A raw token may contain internal punctuation that normalized into spaces (e.g. "«الهم»" -> "الهم",
    // or "الله،والهم" -> "الله والهم"). Check each sub-word individually.
    for (final subWord in normalizedWord.split(' ')) {
      if (subWord.isEmpty) continue;
      if (_matchesSingleNormalizedWord(
        word: subWord,
        term: term,
        isArabic: isArabic,
        isPrefixTerm: isPrefixTerm,
      )) {
        return true;
      }
    }
    return false;
  }

  static bool _matchesSingleNormalizedWord({
    required String word,
    required String term,
    required bool isArabic,
    required bool isPrefixTerm,
  }) {
    if (word == term) return true;
    if (isPrefixTerm && word.startsWith(term)) return true;

    if (!isArabic) return false;

    // Handle "لل" + stem matching "ال" + stem (e.g. "للهم" matches "الهم").
    final termHasAl = term.startsWith('ال') && term.length >= 4 && !_nonArticleAlWords.contains(term);
    final termStem = termHasAl ? term.substring(2) : term;

    if (termHasAl && (word == 'لل$termStem' || word == 'ولل$termStem' || word == 'فلل$termStem')) {
      return true;
    }

    // Strip valid Arabic proclitic prefix ONLY if what remains equals `term` (or startsWith in prefix mode).
    for (final prefix in _procliticPrefixes) {
      if (word.length > prefix.length && word.startsWith(prefix)) {
        final remainder = word.substring(prefix.length);
        // Only strip 1-letter proclitic if remainder equals term directly (e.g. "والهم" -> "الهم",
        // "بالصبر" -> "الصبر", "وصبر" -> "صبر"). Never match inside arbitrary words like "نسالهم".
        if (remainder == term) return true;
        if (isPrefixTerm && remainder.startsWith(term)) return true;
        // Also handle proclitic ending in "ال" (e.g. "والصبر" -> stem "صبر" matching term "ال" + "صبر")
        if (prefix.endsWith('ال') && termHasAl && remainder == termStem) return true;
      }
    }

    return false;
  }
}
