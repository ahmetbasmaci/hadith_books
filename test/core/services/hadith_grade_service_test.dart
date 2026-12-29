import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_books/core/services/hadith_grade_service.dart';

void main() {
  late HadithGradeService service;

  setUp(() {
    service = HadithGradeService();
    service.loadFromMap({
      3: {
        1: ['HS', 'arnaut'],
        50: ['D', 'abdulhamid'],
      },
      5: {
        1: ['S', 'abughuddah'],
      },
    });
  });

  test('Bukhari (1) and Muslim (2) are automatically graded Sahih', () {
    final bukhari = service.getGrade(1, 1);
    final muslim = service.getGrade(2, 42);
    expect(bukhari?.category, HadithGradeCategory.sahih);
    expect(bukhari?.scholarCode, 'bukhari');
    expect(muslim?.category, HadithGradeCategory.sahih);
    expect(muslim?.scholarCode, 'muslim');
  });

  test('Sunan lookup returns approved Sunni/Ashari/Maturidi scholar attributions', () {
    final g1 = service.getGrade(3, 1);
    expect(g1?.gradeCode, 'HS');
    expect(g1?.scholarCode, 'arnaut');
    expect(g1?.category, HadithGradeCategory.sahih);
    expect(g1?.scholar(true), contains('الأرنؤوط'));

    final g2 = service.getGrade(3, 50);
    expect(g2?.gradeCode, 'D');
    expect(g2?.scholarCode, 'abdulhamid');
    expect(g2?.category, HadithGradeCategory.daif);

    final g3 = service.getGrade(5, 1);
    expect(g3?.scholarCode, 'abughuddah');
    expect(g3?.scholar(true), contains('أبو غدة'));
  });

  test('Embedded Arabic ruling extraction attributes author accurately', () {
    final agreed = service.getGrade(9, 10, arabicText: 'وَعَنْ عُمَرَ... مُتَّفَقٌ عَلَيْهِ');
    expect(agreed?.gradeCode, 'AG');
    expect(agreed?.scholarCode, 'agreed');

    final tirmidhiHasan = service.getGrade(4, 99999, arabicText: 'قَالَ أَبُو عِيسَى: هَذَا حَدِيثٌ حَسَنٌ صَحِيحٌ');
    expect(tirmidhiHasan?.gradeCode, 'HS');
    expect(tirmidhiHasan?.scholarCode, 'tirmidhi');

    final riyadSahih = service.getGrade(9, 123, arabicText: 'قَالَ النَّوَوِيُّ: حَدِيثٌ صَحِيحٌ');
    expect(riyadSahih?.gradeCode, 'S');
    expect(riyadSahih?.scholarCode, 'nawawi');
    expect(riyadSahih?.scholar(true), contains('النووي'));

    final nawawi40Hasan = service.getGrade(10, 5, arabicText: 'حَدِيثٌ حَسَنٌ');
    expect(nawawi40Hasan?.gradeCode, 'H');
    expect(nawawi40Hasan?.scholarCode, 'nawawi');

    final bulughSahih = service.getGrade(12, 12, arabicText: 'إِسْنَادُهُ صَحِيحٌ');
    expect(bulughSahih?.gradeCode, 'S');
    expect(bulughSahih?.scholarCode, 'ibnhajar');
    expect(bulughSahih?.scholar(true), contains('ابن حجر'));
  });

  test('Returns null when no verified grade exists (never invents grades)', () {
    final none = service.getGrade(8, 123, arabicText: 'حَدَّثَنَا عَبْدُ اللَّهِ...');
    expect(none, isNull);
  });
}
