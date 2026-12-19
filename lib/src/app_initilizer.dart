import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

import 'injection_manager.dart';

class AppInitilizer {
  AppInitilizer._();

  static Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized();
    await InjectionManager.instance.init();
    await GetStorage.init();
  }
}
