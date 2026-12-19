import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hadith_books/src/app_initilizer.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'src/src.dart';

const String _sentryDsn = String.fromEnvironment('SENTRY_DSN');

void main() async {
  await AppInitilizer.init();

  if (kReleaseMode && _sentryDsn.isNotEmpty) {
    await SentryFlutter.init(
      (options) {
        options.dsn = _sentryDsn;
        options.tracesSampleRate = .01;
      },
      appRunner: () => _runApp(),
    );
  } else {
    _runApp();
  }
}

void _runApp() {
  runApp(const HadithBooksApp());
  //runApp(const UiTestApp());
  //runApp(DevicePreview(enabled: true, builder: (context) => const HadithBooksApp()));
}
