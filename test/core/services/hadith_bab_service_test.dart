import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_books/core/services/hadith_bab_service.dart';
import 'package:hadith_books/features/hadith_home/domain/entities/hadith_book_entity.dart';

void main() {
  test('HadithBab returns localized Arabic/English titles with safe fallbacks', () {
    const b39 = HadithBab(arabic: 'باب الدِّينُ يُسْرٌ', english: 'Chapter: Religion is very easy');
    expect(b39.title(true), 'باب الدِّينُ يُسْرٌ');
    expect(b39.title(false), 'Chapter: Religion is very easy');

    const arabicOnly = HadithBab(arabic: 'باب الإخلاص', english: '');
    expect(arabicOnly.title(true), 'باب الإخلاص');
    expect(arabicOnly.title(false), 'باب الإخلاص');

    const englishOnly = HadithBab(arabic: '', english: 'Chapter: Sincerity');
    expect(englishOnly.title(true), 'Chapter: Sincerity');
    expect(englishOnly.title(false), 'Chapter: Sincerity');
  });

  test('HadithEntity retains SQLite bab and grading fields and HadithBabService is a no-op facade', () async {
    final entity = HadithEntity(
      id: 39,
      chapterId: 2,
      bookId: 1,
      arabic: 'الدِّينُ يُسْرٌ',
      english: HadithEnglishInfo(narrator: 'Abu Huraira', text: 'Religion is very easy'),
      babArabic: 'باب الدِّينُ يُسْرٌ',
      babEnglish: 'Chapter: Religion is very easy',
      gradeCode: 'sahih',
      scholarCode: 'bukhari',
      gradeCategory: 1,
    );

    expect(entity.babArabic, 'باب الدِّينُ يُسْرٌ');
    expect(entity.babEnglish, 'Chapter: Religion is very easy');
    expect(entity.gradeCode, 'sahih');
    expect(entity.scholarCode, 'bukhari');
    expect(entity.gradeCategory, 1);

    final service = HadithBabService();
    await service.ensureLoaded();
    expect(service.getBab(1, 39), isNull);
  });

  test('Only unified SQLite asset exists and legacy JSON assets are removed', () {
    expect(File('assets/database/hadith_search.db.gz').existsSync(), isTrue);
    expect(File('assets/database/hadith_babs.json.gz').existsSync(), isFalse);
    expect(File('assets/database/hadith_grades.json.gz').existsSync(), isFalse);
    expect(File('assets/database/authers.json').existsSync(), isFalse);
    expect(Directory('assets/database/books').existsSync(), isFalse);
  });
}
