import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/src/app_initilizer.dart';
import 'package:hadith_books/src/app_router.dart';
import 'package:hadith_books/src/hadith_books_app.dart';

/// Dedicated simulator-only entrypoint used strictly by Codemagic's `ios-simulator`
/// workflow to record a clean screen walkthrough of the real app UI without
/// modifying `lib/main.dart` or production App Store builds.
Future<void> main() async {
  await AppInitilizer.init();
  runApp(const HadithBooksApp());
  unawaited(_runDemoTour());
}

Future<void> _runDemoTour() async {
  // Let the initial 15-book library screen settle and finish DB initialization
  await Future<void>.delayed(const Duration(seconds: 7));

  final bukhariExtra = HadithBooksEnumCodec().encoder.convert(HadithBooksEnum.bukhari);

  final stops = <(AppRoutes, Object?, int)>[
    (AppRoutes.hadithsViewPage, bukhariExtra, 5),
    (AppRoutes.autherPage, bukhariExtra, 4),
    (AppRoutes.sharhManagerPage, null, 5),
    (AppRoutes.favoritepage, null, 4),
    (AppRoutes.settingsPage, null, 5),
    (AppRoutes.appDeveloperPage, null, 4),
    (AppRoutes.homeHadith, null, 4),
  ];

  for (final (route, extra, seconds) in stops) {
    try {
      appRouter.go(route.path, extra: extra);
    } catch (_) {
      // Keep the tour running even if a route requires transient state
    }
    await Future<void>.delayed(Duration(seconds: seconds));
  }
}
