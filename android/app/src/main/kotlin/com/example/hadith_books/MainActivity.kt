package com.example.hadith_books

import android.content.Context
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val WIDGET_CHANNEL = "com.ahmet.hadithBooks/daily_widget"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { splashScreenView ->
                splashScreenView.remove()
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateDailyWidget" -> {
                        val title = call.argument<String>("title") ?: "حديث اليوم"
                        val text = call.argument<String>("text") ?: ""
                        val source = call.argument<String>("source") ?: ""
                        val grade = call.argument<String>("grade") ?: ""

                        getSharedPreferences(HadithDailyWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
                            .edit()
                            .putString(HadithDailyWidgetProvider.KEY_TITLE, title)
                            .putString(HadithDailyWidgetProvider.KEY_TEXT, text)
                            .putString(HadithDailyWidgetProvider.KEY_SOURCE, source)
                            .putString(HadithDailyWidgetProvider.KEY_GRADE, grade)
                            .apply()

                        HadithDailyWidgetProvider.updateAllWidgets(this)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
