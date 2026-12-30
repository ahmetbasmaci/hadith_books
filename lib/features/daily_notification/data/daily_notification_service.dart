import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/config/daily_notification_strings.dart';
import '../../../core/helpers/hadith_book/hadith_localization_helper.dart';
import '../../../core/services/daily_hadith_service.dart';
import '../../../core/utils/hadith/hadith_text_parser.dart';

typedef NotificationHadithTapCallback = void Function(int bookId, int hadithId);

abstract class IDailyNotificationService {
  Future<void> initialize({NotificationHadithTapCallback? onHadithTap});
  Future<void> consumeLaunchPayload(NotificationHadithTapCallback onHadithTap);
  Future<bool> requestPermission();
  Future<void> scheduleUpcomingDailyHadiths({
    required int hour,
    required int minute,
    required bool isArabic,
  });
  Future<void> cancelAllDailyHadiths();
}

/// Schedules up to 14 unique upcoming daily hadiths (well under iOS's 64 pending limit)
/// using `inexactAllowWhileIdle` on Android (no exact-alarm Play Store policy needed).
/// Includes `bookId:hadithId` payload so tapping opens that exact hadith directly.
class DailyNotificationService implements IDailyNotificationService {
  static const int _baseId = 1000;
  static const int _daysAhead = 14;
  static const String _channelId = 'daily_hadith_channel';

  final IDailyHadithService _dailyHadithService;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  NotificationHadithTapCallback? _onHadithTap;

  DailyNotificationService(this._dailyHadithService);

  void _dispatchPayload(String? payload) {
    if (payload == null || payload.isEmpty) return;
    final parts = payload.split(':');
    if (parts.length != 2) return;
    final bookId = int.tryParse(parts[0]);
    final hadithId = int.tryParse(parts[1]);
    if (bookId != null && hadithId != null && bookId > 0 && hadithId > 0) {
      _onHadithTap?.call(bookId, hadithId);
    }
  }

  @override
  Future<void> initialize({NotificationHadithTapCallback? onHadithTap}) async {
    if (onHadithTap != null) {
      _onHadithTap = onHadithTap;
    }
    if (_initialized || kIsWeb) return;
    try {
      tz.initializeTimeZones();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const settings = InitializationSettings(android: androidInit, iOS: iosInit);
      await _plugin.initialize(
        settings,
        onDidReceiveNotificationResponse: (response) {
          _dispatchPayload(response.payload);
        },
      );
      _initialized = true;
    } catch (_) {
      // Safe no-op on unsupported desktop/test environments
    }
  }

  @override
  Future<void> consumeLaunchPayload(NotificationHadithTapCallback onHadithTap) async {
    if (kIsWeb) return;
    _onHadithTap = onHadithTap;
    await initialize(onHadithTap: onHadithTap);
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details != null && details.didNotificationLaunchApp) {
        _dispatchPayload(details.notificationResponse?.payload);
      }
    } catch (_) {
      // Safe no-op on unsupported platforms
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await initialize();
    try {
      if (Platform.isAndroid) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await android?.requestNotificationsPermission();
        return granted ?? true;
      }
      if (Platform.isIOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await ios?.requestPermissions(
          alert: true,
          badge: false,
          sound: true,
        );
        return granted ?? false;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> cancelAllDailyHadiths() async {
    if (kIsWeb) return;
    await initialize();
    for (int i = 0; i < _daysAhead; i++) {
      try {
        await _plugin.cancel(_baseId + i);
      } catch (_) {}
    }
  }

  @override
  Future<void> scheduleUpcomingDailyHadiths({
    required int hour,
    required int minute,
    required bool isArabic,
  }) async {
    if (kIsWeb) return;
    await initialize();
    await cancelAllDailyHadiths();

    final now = tz.TZDateTime.now(tz.local);
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      DailyNotificationStrings.channelName(isArabic),
      channelDescription: DailyNotificationStrings.channelDescription(isArabic),
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      styleInformation: const BigTextStyleInformation(''),
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: true,
      presentBadge: false,
    );
    final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

    for (int dayOffset = 0; dayOffset < _daysAhead; dayOffset++) {
      var scheduled = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      ).add(Duration(days: dayOffset));

      if (!scheduled.isAfter(now)) {
        scheduled = scheduled.add(const Duration(days: _daysAhead));
      }

      final entry = await _dailyHadithService.getTodayHadith(dayOffset: dayOffset);
      if (entry == null) continue;

      final bookName = HadithLocalizationHelper.getBookName(entry.bookEntity);
      final title = DailyNotificationStrings.notificationTitle(bookName, isArabic);
      final bodyRaw = isArabic
          ? HadithTextParser.formatText(entry.hadith.arabic, hideSanad: true)
          : (entry.hadith.english.text.isNotEmpty
              ? entry.hadith.english.text
              : entry.hadith.arabic);
      final body = bodyRaw.length > 220 ? '${bodyRaw.substring(0, 217)}...' : bodyRaw;
      final payload = '${entry.hadith.bookId}:${entry.hadith.id}';

      try {
        await _plugin.zonedSchedule(
          _baseId + dayOffset,
          title,
          body,
          scheduled,
          details,
          payload: payload,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (_) {
        // Never crash app startup if OS rejects a scheduled slot
      }
    }
  }
}
