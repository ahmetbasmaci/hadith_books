import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_books/core/utils/search/arabic_search_query_builder.dart';

void main() {
  group('ArabicSearchQueryBuilder.isWordLocked', () {
    test('detects trailing space as exact-word lock', () {
      expect(ArabicSearchQueryBuilder.isWordLocked('الهم '), isTrue);
      expect(ArabicSearchQueryBuilder.isWordLocked('الهم  '), isTrue);
      expect(ArabicSearchQueryBuilder.isWordLocked('بر الوالدين '), isTrue);
      expect(ArabicSearchQueryBuilder.isWordLocked('الهم'), isFalse);
      expect(ArabicSearchQueryBuilder.isWordLocked('   '), isFalse);
      expect(ArabicSearchQueryBuilder.isWordLocked(''), isFalse);
    });
  });

  group('ArabicSearchQueryBuilder.expandArabicToken', () {
    test('locked "الهم " keeps only exact word and Arabic proclitics (no derivatives, no pronoun هم)', () {
      final exp = ArabicSearchQueryBuilder.expandArabicToken('الهم', exactOnly: true);

      expect(exp.exactTerms, ['الهم']);
      expect(exp.procliticTerms, containsAll(['والهم', 'بالهم', 'فالهم', 'كالهم', 'للهم']));
      expect(exp.procliticTerms, isNot(contains('هم')));
      expect(exp.rootDerivativeTerms, isEmpty);
    });

    test('unlocked "الهم" ranks exact first, proclitics second, and genuine root forms third', () {
      final exp = ArabicSearchQueryBuilder.expandArabicToken('الهم', exactOnly: false);

      expect(exp.exactTerms, ['الهم']);
      expect(exp.procliticTerms, containsAll(['والهم', 'بالهم', 'للهم']));
      // Must NEVER strip "ال" into bare pronoun "هم" or "هما"
      expect(exp.allTerms, isNot(contains('هم')));
      expect(exp.allTerms, isNot(contains('هما')));
      // Must NEVER generate unrelated roots like "بهمه" (بهمة) or "وهمه" (وهم)
      expect(exp.allTerms, isNot(contains('بهمه')));
      expect(exp.allTerms, isNot(contains('وهمه')));
      // Must include genuine morphological derivatives of همّ
      expect(exp.rootDerivativeTerms, containsAll(['الهموم', 'هموم', 'همه', 'همك', 'مهموم', 'اهمه', 'يهمه']));
    });

    test('unlocked "الصبر" expands exact -> proclitics & stem -> trilateral root forms', () {
      final exp = ArabicSearchQueryBuilder.expandArabicToken('الصبر', exactOnly: false);

      expect(exp.exactTerms, ['الصبر']);
      expect(exp.procliticTerms, containsAll(['والصبر', 'بالصبر', 'للصبر', 'صبر', 'وصبر', 'بصبر']));
      expect(
        exp.rootDerivativeTerms,
        containsAll(['صبرا', 'صابر', 'الصابرين', 'اصبر', 'اصبروا', 'يصبر']),
      );
    });

    test('unlocked "الرحمه" (ta marbuta) expands bound-t and trilateral verb forms', () {
      final exp = ArabicSearchQueryBuilder.expandArabicToken('الرحمه', exactOnly: false);

      expect(exp.exactTerms, ['الرحمه']);
      expect(exp.procliticTerms, containsAll(['والرحمه', 'بالرحمه', 'رحمه']));
      expect(exp.rootDerivativeTerms, containsAll(['رحمته', 'رحمتي', 'يرحم', 'ارحموا', 'الراحمين']));
    });
  });

  group('ArabicSearchQueryBuilder.matchesHighlightTerm', () {
    test('highlights exact "الهم" and its proclitics, never substrings inside unrelated words', () {
      expect(
        ArabicSearchQueryBuilder.matchesHighlightTerm(
          rawWord: 'الْهَمِّ',
          normalizedTerm: 'الهم',
          isArabic: true,
        ),
        isTrue,
      );
      expect(
        ArabicSearchQueryBuilder.matchesHighlightTerm(
          rawWord: 'وَالْهَمِّ',
          normalizedTerm: 'الهم',
          isArabic: true,
        ),
        isTrue,
      );
      expect(
        ArabicSearchQueryBuilder.matchesHighlightTerm(
          rawWord: 'بِالْهَمِّ،',
          normalizedTerm: 'الهم',
          isArabic: true,
        ),
        isTrue,
      );
      expect(
        ArabicSearchQueryBuilder.matchesHighlightTerm(
          rawWord: 'لِلْهَمِّ',
          normalizedTerm: 'الهم',
          isArabic: true,
        ),
        isTrue,
      );

      // CRITICAL: Must NEVER highlight substrings inside unrelated words!
      expect(
        ArabicSearchQueryBuilder.matchesHighlightTerm(
          rawWord: 'نَسْأَلُهُمْ',
          normalizedTerm: 'الهم',
          isArabic: true,
        ),
        isFalse,
      );
      expect(
        ArabicSearchQueryBuilder.matchesHighlightTerm(
          rawWord: 'الْهَمْدَانِيُّ',
          normalizedTerm: 'الهم',
          isArabic: true,
        ),
        isFalse,
      );
      expect(
        ArabicSearchQueryBuilder.matchesHighlightTerm(
          rawWord: 'أَعْمَالَهُمْ',
          normalizedTerm: 'الهم',
          isArabic: true,
        ),
        isFalse,
      );
      expect(
        ArabicSearchQueryBuilder.matchesHighlightTerm(
          rawWord: 'أَمْوَالَهُمْ',
          normalizedTerm: 'الهم',
          isArabic: true,
        ),
        isFalse,
      );
    });

    test('only prefix-matches when term explicitly has trailing * fallback marker', () {
      expect(
        ArabicSearchQueryBuilder.matchesHighlightTerm(
          rawWord: 'الِاسْتِغْفَارُ',
          normalizedTerm: 'الاستغف*',
          isArabic: true,
        ),
        isTrue,
      );
      expect(
        ArabicSearchQueryBuilder.matchesHighlightTerm(
          rawWord: 'الِاسْتِغْفَارُ',
          normalizedTerm: 'الاستغف',
          isArabic: true,
        ),
        isFalse,
      );
    });
  });
}
