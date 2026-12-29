import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../config/daily_notification_strings.dart';
import '../helpers/hadith_book/hadith_localization_helper.dart';
import '../utils/hadith/hadith_text_parser.dart';
import '../utils/resources/app_constants.dart';
import 'daily_hadith_service.dart';

abstract class IDailyWidgetService {
  Future<void> syncTodayHadith(DailyHadithEntry entry, {bool isArabic = true});
}

/// Syncs the daily hadith to the native Android home screen widget via a
/// lightweight zero-dependency MethodChannel (no third-party AGP conflicts).
/// Guarded cleanly on iOS until a WidgetKit Extension App ID & App Group are created.
class DailyWidgetService implements IDailyWidgetService {
  static const MethodChannel _channel = MethodChannel(AppConstants.dailyWidgetChannel);

  @override
  Future<void> syncTodayHadith(DailyHadithEntry entry, {bool isArabic = true}) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final rawText = isArabic
          ? HadithTextParser.formatText(entry.hadith.arabic, hideSanad: true)
          : (entry.hadith.english.text.isNotEmpty
              ? entry.hadith.english.text
              : entry.hadith.arabic);
      final trimmed = rawText.length > 260 ? '${rawText.substring(0, 257)}...' : rawText;
      final bookName = HadithLocalizationHelper.getBookName(entry.bookEntity);
      final source = '$bookName • #${entry.hadith.id}';
      final gradeLabel = entry.grade?.label(isArabic) ?? '';

      await _channel.invokeMethod<void>('updateDailyWidget', <String, String>{
        'title': DailyNotificationStrings.widgetDefaultTitle(isArabic),
        'text': trimmed,
        'source': source,
        'grade': gradeLabel,
      });
    } catch (_) {
      // Never break app startup if home widget update fails
    }
  }
}
