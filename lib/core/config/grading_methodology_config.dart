import '../enums/hadith_books_enum.dart';

enum GradingSourceType {
  sahihayn,
  verifiedOfflineScholars,
  embeddedAuthorRulings,
  originalTextOnly,
}

class ScholarBookReference {
  const ScholarBookReference({
    required this.scholarCode,
    required this.scholarNameAr,
    required this.scholarNameEn,
    required this.referenceBookAr,
    required this.referenceBookEn,
    this.gradedCount,
  });

  final String scholarCode;
  final String scholarNameAr;
  final String scholarNameEn;
  final String referenceBookAr;
  final String referenceBookEn;
  final int? gradedCount;

  String scholarName(bool isArabic) => isArabic ? scholarNameAr : scholarNameEn;
  String referenceBook(bool isArabic) => isArabic ? referenceBookAr : referenceBookEn;
}

class BookGradingReference {
  const BookGradingReference({
    required this.bookId,
    required this.bookEnum,
    required this.sourceType,
    required this.scholars,
    required this.coverageNoteAr,
    required this.coverageNoteEn,
  });

  final int bookId;
  final HadithBooksEnum bookEnum;
  final GradingSourceType sourceType;
  final List<ScholarBookReference> scholars;
  final String coverageNoteAr;
  final String coverageNoteEn;

  String coverageNote(bool isArabic) => isArabic ? coverageNoteAr : coverageNoteEn;
}

/// Single source of truth for the scholarly reference books and editors
/// relied upon for each of the 15 books in the encyclopedia.
/// Strictly limited to mainstream Sunni / Ash'ari / Maturidi / Azhari / Shami scholarship.
class GradingMethodologyConfig {
  GradingMethodologyConfig._();

  static const int totalOfflineVerifiedEntries = 19041;

  static const List<BookGradingReference> books = [
    // 1. Sahihayn
    BookGradingReference(
      bookId: 1,
      bookEnum: HadithBooksEnum.bukhari,
      sourceType: GradingSourceType.sahihayn,
      scholars: [
        ScholarBookReference(
          scholarCode: 'bukhari',
          scholarNameAr: 'الإمام محمد بن إسماعيل البخاري',
          scholarNameEn: 'Imam Muhammad ibn Ismail al-Bukhari',
          referenceBookAr: 'الجامع المسند الصحيح المختصر (صحيح البخاري)',
          referenceBookEn: 'Al-Jami al-Musnad al-Sahih (Sahih al-Bukhari)',
        ),
      ],
      coverageNoteAr: 'جميع أحاديثه المسندة المرفوعة صحيحة بتلقي الأمة لها بالقبول.',
      coverageNoteEn: 'All connected prophetic narrations are universally accepted as Sahih.',
    ),
    BookGradingReference(
      bookId: 2,
      bookEnum: HadithBooksEnum.muslim,
      sourceType: GradingSourceType.sahihayn,
      scholars: [
        ScholarBookReference(
          scholarCode: 'muslim',
          scholarNameAr: 'الإمام مسلم بن الحجاج النيسابوري',
          scholarNameEn: 'Imam Muslim ibn al-Hajjaj al-Naysaburi',
          referenceBookAr: 'المسند الصحيح المختصر (صحيح مسلم)',
          referenceBookEn: 'Al-Musnad al-Sahih (Sahih Muslim)',
        ),
      ],
      coverageNoteAr: 'جميع أحاديثه المسندة صحيحة بتلقي الأمة لها بالقبول.',
      coverageNoteEn: 'All connected narrations are universally accepted as Sahih.',
    ),

    // 2. Four Sunan — Offline Verified Database
    BookGradingReference(
      bookId: 3,
      bookEnum: HadithBooksEnum.abudawud,
      sourceType: GradingSourceType.verifiedOfflineScholars,
      scholars: [
        ScholarBookReference(
          scholarCode: 'arnaut',
          scholarNameAr: 'الشيخ شعيب الأرنؤوط',
          scholarNameEn: "Shaykh Shu'ayb al-Arnaut",
          referenceBookAr: 'تحقيق سنن أبي داود (دار الرسالة العالمية)',
          referenceBookEn: 'Critical Edition of Sunan Abi Dawud (Dar al-Risalah al-Alamiyah)',
          gradedCount: 3171,
        ),
        ScholarBookReference(
          scholarCode: 'abdulhamid',
          scholarNameAr: 'الشيخ محمد محيي الدين عبد الحميد',
          scholarNameEn: 'Shaykh Muhammad Muhyi al-Din Abd al-Hamid',
          referenceBookAr: 'تحقيق سنن أبي داود (المكتبة العصرية)',
          referenceBookEn: 'Edition of Sunan Abi Dawud (Al-Maktabah al-Asriyah)',
          gradedCount: 2053,
        ),
      ],
      coverageNoteAr: 'إجمالي 5,224 حديثاً محكوماً عليها في القاعدة المدمجة دون إنترنت.',
      coverageNoteEn: 'Total of 5,224 graded narrations stored in the offline database.',
    ),
    BookGradingReference(
      bookId: 4,
      bookEnum: HadithBooksEnum.tirmidhi,
      sourceType: GradingSourceType.verifiedOfflineScholars,
      scholars: [
        ScholarBookReference(
          scholarCode: 'maarouf',
          scholarNameAr: 'د. بشار عواد معروف',
          scholarNameEn: 'Dr. Bashar Awad Maarouf',
          referenceBookAr: 'تحقيق الجامع الكبير / سنن الترمذي (دار الغرب الإسلامي)',
          referenceBookEn: "Critical Edition of Al-Jami al-Kabir / Sunan at-Tirmidhi (Dar al-Gharb al-Islami)",
          gradedCount: 2423,
        ),
        ScholarBookReference(
          scholarCode: 'shakir',
          scholarNameAr: 'الشيخ أحمد محمد شاكر',
          scholarNameEn: 'Shaykh Ahmad Muhammad Shakir',
          referenceBookAr: 'تحقيق سنن الترمذي (مطبعة مصطفى البابي الحلبي)',
          referenceBookEn: 'Edition of Sunan at-Tirmidhi (Mustafa al-Babi al-Halabi Press)',
          gradedCount: 1409,
        ),
        ScholarBookReference(
          scholarCode: 'tirmidhi',
          scholarNameAr: 'الإمام أبو عيسى الترمذي',
          scholarNameEn: 'Imam Abu Isa at-Tirmidhi',
          referenceBookAr: 'حكم الإمام الترمذي المضمّن في أصل الكتاب',
          referenceBookEn: "Imam at-Tirmidhi's own ruling embedded in the original text",
        ),
      ],
      coverageNoteAr: 'إجمالي 3,832 حديثاً في القاعدة المدمجة مع الرجوع لحكم الترمذي المضمّن في النص.',
      coverageNoteEn: "Total of 3,832 offline entries, falling back to Imam at-Tirmidhi's in-text ruling.",
    ),
    BookGradingReference(
      bookId: 5,
      bookEnum: HadithBooksEnum.nasai,
      sourceType: GradingSourceType.verifiedOfflineScholars,
      scholars: [
        ScholarBookReference(
          scholarCode: 'abughuddah',
          scholarNameAr: 'العلامة الشيخ عبد الفتاح أبو غدة',
          scholarNameEn: 'Allamah Shaykh Abd al-Fattah Abu Ghuddah',
          referenceBookAr:
              'تحقيق وترقيم وتعليق سنن النسائي بشرح السيوطي وحاشية السندي (مكتب المطبوعات الإسلامية بحلب)',
          referenceBookEn:
              "Edition & Notes on Sunan an-Nasa'i with Suyuti & Sindi (Maktab al-Matbu'at al-Islamiyah, Aleppo)",
          gradedCount: 5656,
        ),
      ],
      coverageNoteAr: 'تغطية شبه كاملة (5,656 حديثاً) بتحقيق العلامة عبد الفتاح أبو غدة.',
      coverageNoteEn: 'Near-complete coverage (5,656 hadiths) edited by Shaykh Abu Ghuddah.',
    ),
    BookGradingReference(
      bookId: 6,
      bookEnum: HadithBooksEnum.ibnmajah,
      sourceType: GradingSourceType.verifiedOfflineScholars,
      scholars: [
        ScholarBookReference(
          scholarCode: 'arnaut',
          scholarNameAr: 'الشيخ شعيب الأرنؤوط',
          scholarNameEn: "Shaykh Shu'ayb al-Arnaut",
          referenceBookAr: 'تحقيق سنن ابن ماجه (دار الرسالة العالمية)',
          referenceBookEn: 'Critical Edition of Sunan Ibn Majah (Dar al-Risalah al-Alamiyah)',
          gradedCount: 3242,
        ),
        ScholarBookReference(
          scholarCode: 'baqi',
          scholarNameAr: 'الأستاذ محمد فؤاد عبد الباقي',
          scholarNameEn: 'Muhammad Fuad Abd al-Baqi',
          referenceBookAr: 'تحقيق وترقيم سنن ابن ماجه (دار إحياء الكتب العربية)',
          referenceBookEn: 'Edition & Numbering of Sunan Ibn Majah (Dar Ihya al-Kutub al-Arabiyah)',
          gradedCount: 1087,
        ),
      ],
      coverageNoteAr: 'إجمالي 4,329 حديثاً محكوماً عليها في القاعدة المدمجة دون إنترنت.',
      coverageNoteEn: 'Total of 4,329 graded narrations stored in the offline database.',
    ),

    // 3. Embedded Author Rulings
    BookGradingReference(
      bookId: 9,
      bookEnum: HadithBooksEnum.riyadAssalihin,
      sourceType: GradingSourceType.embeddedAuthorRulings,
      scholars: [
        ScholarBookReference(
          scholarCode: 'nawawi',
          scholarNameAr: 'الإمام يحيى بن شرف النووي',
          scholarNameEn: 'Imam Yahya ibn Sharaf al-Nawawi',
          referenceBookAr: 'تخريج وأحكام الإمام النووي المضمّنة في كتاب رياض الصالحين',
          referenceBookEn: "Imam al-Nawawi's embedded attributions & rulings in Riyad as-Salihin",
          gradedCount: 1712,
        ),
      ],
      coverageNoteAr:
          'يُستخلص التخريج والحكم (متفق عليه / رواه البخاري أو مسلم / صحيح / حسن) مباشرة من نص الكتاب.',
      coverageNoteEn:
          'Rulings (Agreed Upon / Bukhari / Muslim / Sahih / Hasan) are extracted directly from the text.',
    ),
    BookGradingReference(
      bookId: 12,
      bookEnum: HadithBooksEnum.bulughAlmaram,
      sourceType: GradingSourceType.embeddedAuthorRulings,
      scholars: [
        ScholarBookReference(
          scholarCode: 'ibnhajar',
          scholarNameAr: 'الحافظ ابن حجر العسقلاني',
          scholarNameEn: 'Al-Hafiz Ibn Hajar al-Asqalani',
          referenceBookAr: 'تخريج وأحكام الحافظ ابن حجر المضمّنة في بلوغ المرام من أدلة الأحكام',
          referenceBookEn: "Ibn Hajar's embedded rulings in Bulugh al-Maram min Adillat al-Ahkam",
          gradedCount: 988,
        ),
      ],
      coverageNoteAr:
          'يُستخلص الحكم والتخريج (متفق عليه / رواه الشيخان / صححه / إسناده صحيح أو حسن أو ضعيف) من نص الكتاب.',
      coverageNoteEn:
          'Attributions and chain rulings are extracted directly from the original text of Bulugh al-Maram.',
    ),
    BookGradingReference(
      bookId: 10,
      bookEnum: HadithBooksEnum.nawawi40,
      sourceType: GradingSourceType.embeddedAuthorRulings,
      scholars: [
        ScholarBookReference(
          scholarCode: 'nawawi',
          scholarNameAr: 'الإمام يحيى بن شرف النووي',
          scholarNameEn: 'Imam Yahya ibn Sharaf al-Nawawi',
          referenceBookAr: 'الأربعون النووية وتخريجها المضمّن في النص',
          referenceBookEn: "Al-Arba'in al-Nawawiyah with its embedded source attributions",
        ),
      ],
      coverageNoteAr:
          'جلّ أحاديثها في الصحيحين أو مما صححه وحسنه أئمة الحديث، وتُعرض أحكامها المضمّنة في النص.',
      coverageNoteEn:
          'Most narrations are in the Two Sahihs or graded authentic by classical imams; in-text rulings are shown.',
    ),
    BookGradingReference(
      bookId: 15,
      bookEnum: HadithBooksEnum.qudsi40,
      sourceType: GradingSourceType.embeddedAuthorRulings,
      scholars: [
        ScholarBookReference(
          scholarCode: 'embedded',
          scholarNameAr: 'التخريج المضمّن في الكتاب',
          scholarNameEn: 'In-text source attribution',
          referenceBookAr: 'الأربعون القدسية (التخريج المضمّن في النص)',
          referenceBookEn: 'Forty Hadith Qudsi (embedded source attributions)',
          gradedCount: 34,
        ),
      ],
      coverageNoteAr: 'تُستخلص إشارات التخريج (البخاري / مسلم / متفق عليه) مباشرة من نص الكتاب.',
      coverageNoteEn: 'Source attributions (Bukhari / Muslim / Agreed Upon) are extracted from the text.',
    ),

    // 4. Original Text Only (No External Grade Badge)
    BookGradingReference(
      bookId: 7,
      bookEnum: HadithBooksEnum.malik,
      sourceType: GradingSourceType.originalTextOnly,
      scholars: [
        ScholarBookReference(
          scholarCode: 'embedded',
          scholarNameAr: 'الإمام مالك بن أنس',
          scholarNameEn: 'Imam Malik ibn Anas',
          referenceBookAr: 'موطأ الإمام مالك بن أنس',
          referenceBookEn: 'Muwatta Imam Malik',
        ),
      ],
      coverageNoteAr:
          'يُعرض بنصه الأصلي دون فرض حكم خارجي، وتُعدّ مسنداته من أصح دواوين السنة وأصول الصحيحين.',
      coverageNoteEn:
          'Displayed in its original text without external grading badges; its connected narrations are among the most authentic sources.',
    ),
    BookGradingReference(
      bookId: 8,
      bookEnum: HadithBooksEnum.ahmed,
      sourceType: GradingSourceType.originalTextOnly,
      scholars: [
        ScholarBookReference(
          scholarCode: 'embedded',
          scholarNameAr: 'الإمام أحمد بن حنبل',
          scholarNameEn: 'Imam Ahmad ibn Hanbal',
          referenceBookAr: 'مسند الإمام أحمد بن حنبل',
          referenceBookEn: 'Musnad Imam Ahmad ibn Hanbal',
        ),
      ],
      coverageNoteAr:
          'يُعرض بنصه الأصلي دون إضافة شارة حكم خارجية حالياً (والمعتمد علمياً عند أهل السنة في تحقيقه هو تحقيق الشيخ شعيب الأرنؤوط — مؤسسة الرسالة).',
      coverageNoteEn:
          "Displayed without external badges for now. The trusted mainstream edition for grading is Shaykh Shu'ayb al-Arnaut's edition (Mu'assasat al-Risalah).",
    ),
    BookGradingReference(
      bookId: 14,
      bookEnum: HadithBooksEnum.darimi,
      sourceType: GradingSourceType.originalTextOnly,
      scholars: [
        ScholarBookReference(
          scholarCode: 'embedded',
          scholarNameAr: 'الإمام عبد الله بن عبد الرحمن الدارمي',
          scholarNameEn: 'Imam Abdullah ibn Abd al-Rahman al-Darimi',
          referenceBookAr: 'سنن (مسند) الإمام الدارمي',
          referenceBookEn: 'Sunan (Musnad) al-Darimi',
        ),
      ],
      coverageNoteAr: 'يُعرض بنصه الأصلي دون إضافة شارة حكم خارجية حالياً.',
      coverageNoteEn: 'Displayed in its original text without external grading badges for now.',
    ),
    BookGradingReference(
      bookId: 13,
      bookEnum: HadithBooksEnum.aladabAlmufrad,
      sourceType: GradingSourceType.originalTextOnly,
      scholars: [
        ScholarBookReference(
          scholarCode: 'embedded',
          scholarNameAr: 'الإمام محمد بن إسماعيل البخاري',
          scholarNameEn: 'Imam Muhammad ibn Ismail al-Bukhari',
          referenceBookAr: 'الأدب المفرد للإمام البخاري',
          referenceBookEn: 'Al-Adab al-Mufrad by Imam al-Bukhari',
        ),
      ],
      coverageNoteAr:
          'يُعرض بنصه الأصلي دون إضافة شارة حكم خارجية حالياً، ولم تُعتمد فيه تصحيحات أو تضعيفات غير معتمدة.',
      coverageNoteEn:
          'Displayed in its original text without external grading badges; non-mainstream gradings are intentionally excluded.',
    ),
    BookGradingReference(
      bookId: 11,
      bookEnum: HadithBooksEnum.shamailMuhammadiyah,
      sourceType: GradingSourceType.originalTextOnly,
      scholars: [
        ScholarBookReference(
          scholarCode: 'embedded',
          scholarNameAr: 'الإمام أبو عيسى الترمذي',
          scholarNameEn: 'Imam Abu Isa at-Tirmidhi',
          referenceBookAr: 'الشمائل المحمدية للإمام الترمذي',
          referenceBookEn: 'Al-Shamail al-Muhammadiyah by Imam at-Tirmidhi',
        ),
      ],
      coverageNoteAr: 'يُعرض بنصه الأصلي دون إضافة شارة حكم خارجية حالياً.',
      coverageNoteEn: 'Displayed in its original text without external grading badges for now.',
    ),
  ];

  static BookGradingReference? forBook(int bookId) {
    for (final book in books) {
      if (book.bookId == bookId) return book;
    }
    return null;
  }

  static List<BookGradingReference> bySourceType(GradingSourceType type) {
    return books.where((b) => b.sourceType == type).toList(growable: false);
  }

  static String referenceBookFor(int bookId, String scholarCode, bool isArabic) {
    final bookRef = forBook(bookId);
    if (bookRef != null) {
      for (final scholar in bookRef.scholars) {
        if (scholar.scholarCode == scholarCode) {
          return scholar.referenceBook(isArabic);
        }
      }
    }

    if (scholarCode == 'agreed') {
      return isArabic
          ? 'صحيح البخاري وصحيح مسلم (متفق عليه)'
          : 'Sahih al-Bukhari & Sahih Muslim (Agreed Upon)';
    }
    if (scholarCode == 'bukhari') {
      return isArabic
          ? 'الجامع المسند الصحيح المختصر (صحيح البخاري)'
          : 'Al-Jami al-Musnad al-Sahih (Sahih al-Bukhari)';
    }
    if (scholarCode == 'muslim') {
      return isArabic
          ? 'المسند الصحيح المختصر (صحيح مسلم)'
          : 'Al-Musnad al-Sahih (Sahih Muslim)';
    }

    if (bookRef != null && bookRef.scholars.isNotEmpty) {
      return bookRef.scholars.first.referenceBook(isArabic);
    }

    return isArabic ? 'حكم مضمّن في أصل الكتاب' : 'Ruling embedded in the original text';
  }
}
