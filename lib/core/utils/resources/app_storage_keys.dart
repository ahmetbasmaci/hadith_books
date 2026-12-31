import '../../enums/hadith_books_enum.dart';

class AppStorageKeys {
  AppStorageKeys._();

  static const String onBoardPageViewed = 'onBoardPageViewed';
  static const String theme = 'theme';
  static const String locale = 'locale';
  static const String fontSize = 'fontSize';
  static const String selectedHadithsInSearch = 'selectedHadithsInSearch';
  static const String selectedHadithsInFavorite = 'selectedHadithsInFavorite';
  static const String hadithViewType = 'hadithViewType';
  static const String hadithFontStyle = 'hadithFontStyle';
  static const String isTextsExpanded = 'isTextsExpanded';
  static const String searchDbVersion = 'searchDbVersion';
  static const String hideSanad = 'hideSanad';
  static const String colorizeHadithText = 'colorizeHadithText';
  static const String showGharibHighlights = 'showGharibHighlights';
  static const String splitSharhRatio = 'splitSharhRatio';
  static const String lastOpenedBookName = 'lastOpenedBookName';
  static const String dailyGoalTarget = 'dailyGoalTarget';
  static const String dailyReadDate = 'dailyReadDate';
  static const String dailyReadKeys = 'dailyReadKeys';
  static const String readingStreakCount = 'readingStreakCount';
  static const String readingStreakLastCompletedDate = 'readingStreakLastCompletedDate';
  static const String dailyNotificationEnabled = 'dailyNotificationEnabled';
  static const String dailyNotificationHour = 'dailyNotificationHour';
  static const String dailyNotificationMinute = 'dailyNotificationMinute';

  static String lastReadedHadithBook(HadithBooksEnum hadithBooksEnum) => 'lastReadedHadithBook_${hadithBooksEnum.name}';
  static String lastReadedHadithChapterIndex(HadithBooksEnum hadithBooksEnum) =>
      'lastReadedHadithChapterIndex_${hadithBooksEnum.name}';
  static String lastReadedHadithItemIndex(HadithBooksEnum hadithBooksEnum) =>
      'lastReadedHadithItemIndex_${hadithBooksEnum.name}';
  static String lastReadedHadithItemId(HadithBooksEnum hadithBooksEnum) =>
      'lastReadedHadithItemId_${hadithBooksEnum.name}';
}
