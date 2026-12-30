import 'package:flutter/foundation.dart';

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

  factory HadithGrade.fromCodes(String gradeCode, String scholarCode) {
    return HadithGrade(
      category: HadithGradeService.categoryForCode(gradeCode),
      gradeCode: gradeCode,
      scholarCode: scholarCode,
    );
  }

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
  HadithGrade? getGrade(
    int bookId,
    int hadithId, {
    String? arabicText,
    String? gradeCode,
    String? scholarCode,
  });
}

/// Zero-JSON scholarly grading resolver.
/// Primary grades come directly from SQLite columns (`grade_code`, `scholar_code`)
/// on each `HadithEntity`. Falls back safely to Bukhari/Muslim agreement and
/// explicit embedded author rulings when a standalone text is provided.
class HadithGradeService implements IHadithGradeService {
  Map<int, Map<int, List<String>>> _grades = const {};

  static final RegExp _tashkeelRegex = RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u200f\u200e]');
  static final RegExp _alefRegex = RegExp(r'[أإآٱ]');

  @visibleForTesting
  void loadFromMap(Map<int, Map<int, List<String>>> map) {
    _grades = map;
  }

  @override
  Future<void> ensureLoaded() async {
    // Zero JSON loading: grades live directly inside SQLite `hadiths` table.
  }

  @override
  HadithGrade? getGrade(
    int bookId,
    int hadithId, {
    String? arabicText,
    String? gradeCode,
    String? scholarCode,
  }) {
    // 1. Precomputed SQLite columns (instant, zero RAM overhead)
    if (gradeCode != null &&
        gradeCode.isNotEmpty &&
        scholarCode != null &&
        scholarCode.isNotEmpty) {
      return HadithGrade.fromCodes(gradeCode, scholarCode);
    }

    // 2. Bukhari (1) and Muslim (2) are universally agreed Sahih collections.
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

    // 3. Optional test-injected map
    final bookMap = _grades[bookId];
    if (bookMap != null) {
      final pair = bookMap[hadithId];
      if (pair != null && pair.length >= 2) {
        return HadithGrade.fromCodes(pair[0], pair[1]);
      }
    }

    // 4. Fallback: extract explicit scholarly rulings embedded in Arabic text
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

  static HadithGradeCategory categoryForCode(String code) {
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
