package com.example.hadith_books

import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val WIDGET_CHANNEL = "com.ahmet.hadithBooks/daily_widget"
        const val EXTRA_BOOK_ID = "extra_book_id"
        const val EXTRA_HADITH_ID = "extra_hadith_id"
    }

    private var methodChannel: MethodChannel? = null
    private var pendingHadithTarget: Map<String, Int>? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { splashScreenView ->
                splashScreenView.remove()
            }
        }
        captureWidgetIntent(intent, notifyIfAttached = false)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        captureWidgetIntent(intent, notifyIfAttached = true)
    }

    private fun captureWidgetIntent(intent: Intent?, notifyIfAttached: Boolean) {
        if (intent == null) return
        val bookId = intent.getIntExtra(EXTRA_BOOK_ID, -1)
        val hadithId = intent.getIntExtra(EXTRA_HADITH_ID, -1)
        if (bookId > 0 && hadithId > 0) {
            val payload = mapOf("bookId" to bookId, "hadithId" to hadithId)
            intent.removeExtra(EXTRA_BOOK_ID)
            intent.removeExtra(EXTRA_HADITH_ID)
            if (notifyIfAttached && methodChannel != null) {
                methodChannel?.invokeMethod("openHadith", payload)
            } else {
                pendingHadithTarget = payload
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
        methodChannel = channel
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "updateDailyWidget" -> {
                    val title = call.argument<String>("title") ?: "حديث اليوم"
                    val text = call.argument<String>("text") ?: ""
                    val source = call.argument<String>("source") ?: ""
                    val grade = call.argument<String>("grade") ?: ""
                    val bookId = call.argument<Int>("bookId") ?: 1
                    val hadithId = call.argument<Int>("hadithId") ?: 1

                    getSharedPreferences(HadithDailyWidgetProvider.PREFS_NAME, Context.MODE_PRIVATE)
                        .edit()
                        .putString(HadithDailyWidgetProvider.KEY_TITLE, title)
                        .putString(HadithDailyWidgetProvider.KEY_TEXT, text)
                        .putString(HadithDailyWidgetProvider.KEY_SOURCE, source)
                        .putString(HadithDailyWidgetProvider.KEY_GRADE, grade)
                        .putInt(HadithDailyWidgetProvider.KEY_BOOK_ID, bookId)
                        .putInt(HadithDailyWidgetProvider.KEY_HADITH_ID, hadithId)
                        .apply()

                    HadithDailyWidgetProvider.updateAllWidgets(this)
                    result.success(null)
                }
                "consumePendingWidgetHadith" -> {
                    val target = pendingHadithTarget
                    pendingHadithTarget = null
                    result.success(target)
                }
                else -> result.notImplemented()
            }
        }
    }
}
