import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../config/reading_strings.dart';

enum HadithGradeCategory { sahih, hasan, daif, mawdu, other }

class HadithGrade {
  final HadithGradeCategory category;
  final String gradeCode;
  final String scholarCode;

  const HadithGrade({
    required this.category,
    required this.gradeCode,
    required this.scholarCode,
  });

  String label(bool isArabic) {
    switch (gradeCode) {
      case 'S':
        return ReadingStrings.gradeSahih(isArabic);
      case 'AG':
        return ReadingStrings.gradeAgreed(isArabic);
      case 'HS':
        return ReadingStrings.gradeHasanSahih(isArabic);
      case 'H':
        return ReadingStrings.gradeHasan(isArabic);
      case 'SG':
        return ReadingStrings.gradeSahihLighairihi(isArabic);
      case 'HG':
        return ReadingStrings.gradeHasanLighairihi(isArabic);
      case 'D':
        return ReadingStrings.gradeDaif(isArabic);
      case 'DJ':
        return ReadingStrings.gradeDaifJiddan(isArabic);
      case 'M':
        return ReadingStrings.gradeMawdu(isArabic);
      case 'MQ':
        return ReadingStrings.gradeMawquf(isArabic);
      default:
        return ReadingStrings.gradeSahih(isArabic);
    }
  }

  String scholar(bool isArabic) {
    switch (scholarCode) {
      case 'bukhari':
        return ReadingStrings.scholarBukhari(isArabic);
      case 'muslim':
        return ReadingStrings.scholarMuslim(isArabic);
      case 'agreed':
        return ReadingStrings.scholarAgreed(isArabic);
      case 'abughuddah':
        return ReadingStrings.scholarAbuGhuddah(isArabic);
      case 'arnaut':
        return ReadingStrings.scholarArnaut(isArabic);
      case 'abdulhamid':
        return ReadingStrings.scholarAbdulHamid(isArabic);
      case 'maarouf':
        return ReadingStrings.scholarMaarouf(isArabic);
      case 'shakir':
        return ReadingStrings.scholarShakir(isArabic);
      case 'baqi':
        return ReadingStrings.scholarBaqi(isArabic);
      case 'tirmidhi':
        return ReadingStrings.scholarTirmidhi(isArabic);
      case 'nawawi':
        return ReadingStrings.scholarNawawi(isArabic);
      case 'ibnhajar':
        return ReadingStrings.scholarIbnHajar(isArabic);
      default:
        return ReadingStrings.scholarEmbedded(isArabic);
    }
  }

  String fullAttribution(bool isArabic) =>
      ReadingStrings.gradeAttribution(scholar(isArabic), label(isArabic), isArabic);
}

abstract class IHadithGradeService {
  Future<void> ensureLoaded();
  HadithGrade? getGrade(int bookId, int hadithId, {String? arabicText});
}

Map<int, Map<int, List<String>>> _decodeGradesGzip(Uint8List bytes) {
  final raw = gzip.decode(bytes);
  final jsonMap = jsonDecode(utf8.decode(raw)) as Map<String, dynamic>;
  final result = <int, Map<int, List<String>>>{};
  jsonMap.forEach((bookKey, val) {
    final bookId = int.tryParse(bookKey);
    if (bookId == null || val is! Map<String, dynamic>) return;
    final bookEntries = <int, List<String>>{};
    val.forEach((hadithKey, pair) {
      final hId = int.tryParse(hadithKey);
      if (hId == null || pair is! List || pair.length < 2) return;
      bookEntries[hId] = [pair[0].toString(), pair[1].toString()];
    });
    result[bookId] = bookEntries;
  });
  return result;
}

class HadithGradeService implements IHadithGradeService {
  static const String _assetPath = 'assets/database/hadith_grades.json.gz';

  Map<int, Map<int, List<String>>> _grades = const {};
  Future<void>? _loadFuture;
  bool _loaded = false;

  static final RegExp _tashkeelRegex = RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u200f\u200e]');
  static final RegExp _alefRegex = RegExp(r'[أإآٱ]');

  @visibleForTesting
  void loadFromMap(Map<int, Map<int, List<String>>> map) {
    _grades = map;
    _loaded = true;
  }

  @override
  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loadFuture ??= _loadAsset();
    try {
      await _loadFuture;
    } catch (_) {
      _loadFuture = null;
    }
  }

  Future<void> _loadAsset() async {
    try {
      final data = await rootBundle.load(_assetPath);
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      _grades = await compute(_decodeGradesGzip, bytes);
      _loaded = true;
    } catch (_) {
      _grades = const {};
      _loaded = true;
    }
  }

  @override
  HadithGrade? getGrade(int bookId, int hadithId, {String? arabicText}) {
    // Bukhari (1) and Muslim (2) are universally agreed Sahih collections.
    if (bookId == 1) {
      return const HadithGrade(
        category: HadithGradeCategory.sahih,
        gradeCode: 'S',
        scholarCode: 'bukhari',
      );
    }
    if (bookId == 2) {
      return const HadithGrade(
        category: HadithGradeCategory.sahih,
        gradeCode: 'S',
        scholarCode: 'muslim',
      );
    }

    // Lookup in offline verified scholarly grading map (books 3..7).
    final bookMap = _grades[bookId];
    if (bookMap != null) {
      final pair = bookMap[hadithId];
      if (pair != null && pair.length >= 2) {
        return HadithGrade(
          category: _categoryForCode(pair[0]),
          gradeCode: pair[0],
          scholarCode: pair[1],
        );
      }
    }

    // Fallback: extract explicit scholarly rulings embedded in the Arabic text
    // (covers Riyad as-Salihin, Bulugh al-Maram, Nawawi 40, Qudsi 40, and Tirmidhi).
    if (arabicText != null && arabicText.isNotEmpty) {
      return _extractEmbeddedGrade(bookId, arabicText);
    }

    return null;
  }

  HadithGrade? _extractEmbeddedGrade(int bookId, String arabicText) {
    final norm = arabicText
        .replaceAll(_tashkeelRegex, '')
        .replaceAll(_alefRegex, 'ا');

    if (norm.contains('متفق عليه')) {
      return const HadithGrade(
        category: HadithGradeCategory.sahih,
        gradeCode: 'AG',
        scholarCode: 'agreed',
      );
    }
    if (norm.contains('رواه البخاري ومسلم')) {
      return const HadithGrade(
        category: HadithGradeCategory.sahih,
        gradeCode: 'AG',
        scholarCode: 'agreed',
      );
    }
    if (norm.contains('رواه البخاري')) {
      return const HadithGrade(
        category: HadithGradeCategory.sahih,
        gradeCode: 'S',
        scholarCode: 'bukhari',
      );
    }
    if (norm.contains('رواه مسلم')) {
      return const HadithGrade(
        category: HadithGradeCategory.sahih,
        gradeCode: 'S',
        scholarCode: 'muslim',
      );
    }

    final String scholar;
    if (bookId == 4) {
      scholar = 'tirmidhi';
    } else if (bookId == 9 || bookId == 10) {
      scholar = 'nawawi';
    } else if (bookId == 12) {
      scholar = 'ibnhajar';
    } else {
      scholar = 'embedded';
    }
    if (norm.contains('حديث حسن صحيح')) {
      return HadithGrade(
        category: HadithGradeCategory.sahih,
        gradeCode: 'HS',
        scholarCode: scholar,
      );
    }
    if (norm.contains('حديث صحيح') || norm.contains('اسناده صحيح')) {
      return HadithGrade(
        category: HadithGradeCategory.sahih,
        gradeCode: 'S',
        scholarCode: scholar,
      );
    }
    if (norm.contains('حديث حسن') || norm.contains('اسناده حسن')) {
      return HadithGrade(
        category: HadithGradeCategory.hasan,
        gradeCode: 'H',
        scholarCode: scholar,
      );
    }
    if (norm.contains('حديث ضعيف') || norm.contains('اسناده ضعيف')) {
      return HadithGrade(
        category: HadithGradeCategory.daif,
        gradeCode: 'D',
        scholarCode: scholar,
      );
    }

    return null;
  }

  static HadithGradeCategory _categoryForCode(String code) {
    switch (code) {
      case 'S':
      case 'AG':
      case 'HS':
      case 'SG':
        return HadithGradeCategory.sahih;
      case 'H':
      case 'HG':
        return HadithGradeCategory.hasan;
      case 'D':
      case 'DJ':
        return HadithGradeCategory.daif;
      case 'M':
        return HadithGradeCategory.mawdu;
      default:
        return HadithGradeCategory.other;
    }
  }
}
