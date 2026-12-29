import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_books/core/config/grading_methodology_config.dart';
import 'package:hadith_books/core/config/grading_methodology_strings.dart';
import 'package:hadith_books/core/enums/hadith_books_enum.dart';

void main() {
  test('GradingMethodologyConfig covers all 15 HadithBooksEnum values with unique IDs', () {
    final configuredIds = GradingMethodologyConfig.books.map((b) => b.bookId).toList();
    final enumIds = HadithBooksEnum.values.map((e) => e.bookId).toSet();

    expect(configuredIds.toSet().length, configuredIds.length);
    expect(configuredIds.length, HadithBooksEnum.values.length);
    expect(configuredIds.toSet(), enumIds);
  });

  test('Contains zero disallowed Salafi grader references in Arabic or English', () {
    final buffer = StringBuffer();
    for (final book in GradingMethodologyConfig.books) {
      buffer
        ..writeln(book.coverageNoteAr)
        ..writeln(book.coverageNoteEn);
      for (final s in book.scholars) {
        buffer
          ..writeln(s.scholarCode)
          ..writeln(s.scholarNameAr)
          ..writeln(s.scholarNameEn)
          ..writeln(s.referenceBookAr)
          ..writeln(s.referenceBookEn);
      }
    }

    for (final isArabic in [true, false]) {
      buffer
        ..writeln(GradingMethodologyStrings.pageTitle(isArabic))
        ..writeln(GradingMethodologyStrings.entryTitle(isArabic))
        ..writeln(GradingMethodologyStrings.entrySubtitle(isArabic))
        ..writeln(GradingMethodologyStrings.popupMenuTitle(isArabic))
        ..writeln(GradingMethodologyStrings.heroTitle(isArabic))
        ..writeln(GradingMethodologyStrings.heroSubtitle(isArabic))
        ..writeln(GradingMethodologyStrings.heroDescription(isArabic))
        ..writeln(GradingMethodologyStrings.step1Title(isArabic))
        ..writeln(GradingMethodologyStrings.step1Body(isArabic))
        ..writeln(GradingMethodologyStrings.step2Title(isArabic))
        ..writeln(GradingMethodologyStrings.step2Body(isArabic))
        ..writeln(GradingMethodologyStrings.step3Title(isArabic))
        ..writeln(GradingMethodologyStrings.step3Body(isArabic))
        ..writeln(GradingMethodologyStrings.legendTitle(isArabic))
        ..writeln(GradingMethodologyStrings.legendSahihDesc(isArabic))
        ..writeln(GradingMethodologyStrings.legendHasanDesc(isArabic))
        ..writeln(GradingMethodologyStrings.legendDaifDesc(isArabic))
        ..writeln(GradingMethodologyStrings.legendOtherDesc(isArabic));
    }

    final text = buffer.toString().toLowerCase();
    for (final forbidden in ['albani', 'hilali', 'zubair', 'الألباني', 'الهلالي', 'زبير']) {
      expect(text.contains(forbidden), isFalse, reason: 'Found forbidden term: $forbidden');
    }
  });

  test('referenceBookFor resolves cleanly for all active scholar codes', () {
    const cases = <(int, String, String)>[
      (1, 'bukhari', 'صحيح البخاري'),
      (2, 'muslim', 'صحيح مسلم'),
      (9, 'agreed', 'متفق عليه'),
      (3, 'arnaut', 'أبي داود'),
      (3, 'abdulhamid', 'المكتبة العصرية'),
      (4, 'maarouf', 'الغرب الإسلامي'),
      (4, 'shakir', 'الحلبي'),
      (4, 'tirmidhi', 'الترمذي'),
      (5, 'abughuddah', 'النسائي'),
      (6, 'arnaut', 'ابن ماجه'),
      (6, 'baqi', 'إحياء الكتب العربية'),
      (9, 'nawawi', 'رياض الصالحين'),
      (12, 'ibnhajar', 'بلوغ المرام'),
    ];

    for (final (bookId, scholarCode, expectedSubstring) in cases) {
      final refAr = GradingMethodologyConfig.referenceBookFor(bookId, scholarCode, true);
      final refEn = GradingMethodologyConfig.referenceBookFor(bookId, scholarCode, false);
      expect(refAr, contains(expectedSubstring));
      expect(refEn.trim(), isNotEmpty);
    }
  });
}
