import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

import 'injection_manager.dart';

class AppInitilizer {
  AppInitilizer._();

  static Future<void> init() async {
    WidgetsFlutterBinding.ensureInitialized();
    // Initialize local storage BEFORE DI so every service/cubit reads live persisted values safely.
    await GetStorage.init();
    await InjectionManager.instance.init();
  }
}
