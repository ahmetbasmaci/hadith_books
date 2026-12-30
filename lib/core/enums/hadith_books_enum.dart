import 'package:hadith_books/config/local/l10n.dart';
import 'package:hadith_books/core/core.dart';

enum HadithBooksEnum {
  bukhari(1, AppImages.bukhari, 97, 7277),
  muslim(2, AppImages.muslim, 57, 7459),
  abudawud(3, AppImages.abudawud, 43, 5276),
  tirmidhi(4, AppImages.tirmidhi, 47, 4053),
  nasai(5, AppImages.nasai, 52, 5768),
  ibnmajah(6, AppImages.ibnmajah, 38, 4345),
  malik(7, AppImages.malik, 61, 1985),
  ahmed(8, AppImages.ahmed, 13, 1374),
  riyadAssalihin(9, AppImages.riyadAssalihin, 20, 1896),
  nawawi40(10, AppImages.nawawi40, 1, 42),
  shamailMuhammadiyah(11, AppImages.shamailMuhammadiyah, 57, 402),
  bulughAlmaram(12, AppImages.bulughAlmaram, 16, 1767),
  aladabAlmufrad(13, AppImages.aladabAlmufrad, 57, 1326),
  darimi(14, AppImages.darimi, 24, 3406),
  qudsi40(15, AppImages.qudsi40, 1, 40),
  ;

  final int bookId;
  final String bookImage;
  final int booksCount;
  final int hadithsCount;

  const HadithBooksEnum(this.bookId, this.bookImage, this.booksCount, this.hadithsCount);

  static HadithBooksEnum? fromBookId(int bookId) {
    for (final b in HadithBooksEnum.values) {
      if (b.bookId == bookId) return b;
    }
    return null;
  }
}

extension HadithBooksEnumExtension on HadithBooksEnum {
  String get bookName {
    final ctx = AppConstants.navigatorKey.currentContext;
    if (ctx == null) return name;
    return AppStrings.of(ctx).bookName(name);
  }
}
