import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../config/daily_notification_strings.dart';
import '../helpers/hadith_book/hadith_localization_helper.dart';
import '../utils/hadith/hadith_text_parser.dart';
import '../utils/resources/app_constants.dart';
import 'daily_hadith_service.dart';

typedef HadithDeepLinkCallback = void Function(int bookId, int hadithId);

abstract class IDailyWidgetService {
  Future<void> syncTodayHadith(DailyHadithEntry entry, {bool isArabic = true});
  Future<void> initializeDeepLinkHandler(HadithDeepLinkCallback onOpenHadith);
}

/// Syncs the daily hadith to the native Android home screen widget via a
/// lightweight zero-dependency MethodChannel and handles widget tap deep links.
class DailyWidgetService implements IDailyWidgetService {
  static const MethodChannel _channel = MethodChannel(AppConstants.dailyWidgetChannel);
  bool _handlerRegistered = false;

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

      await _channel.invokeMethod<void>('updateDailyWidget', <String, dynamic>{
        'title': DailyNotificationStrings.widgetDefaultTitle(isArabic),
        'text': trimmed,
        'source': source,
        'grade': gradeLabel,
        'bookId': entry.hadith.bookId,
        'hadithId': entry.hadith.id,
      });
    } catch (_) {
      // Never break app startup if home widget update fails
    }
  }

  @override
  Future<void> initializeDeepLinkHandler(HadithDeepLinkCallback onOpenHadith) async {
    if (kIsWeb || !Platform.isAndroid) return;
    if (!_handlerRegistered) {
      _handlerRegistered = true;
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'openHadith' && call.arguments is Map) {
          final args = Map<dynamic, dynamic>.from(call.arguments as Map);
          final bId = (args['bookId'] as num?)?.toInt();
          final hId = (args['hadithId'] as num?)?.toInt();
          if (bId != null && hId != null && bId > 0 && hId > 0) {
            onOpenHadith(bId, hId);
          }
        }
      });
    }

    try {
      final pending = await _channel.invokeMethod<Map<dynamic, dynamic>>('consumePendingWidgetHadith');
      if (pending != null) {
        final bId = (pending['bookId'] as num?)?.toInt();
        final hId = (pending['hadithId'] as num?)?.toInt();
        if (bId != null && hId != null && bId > 0 && hId > 0) {
          onOpenHadith(bId, hId);
        }
      }
    } catch (_) {
      // Safe no-op if platform channel not yet ready
    }
  }
}
