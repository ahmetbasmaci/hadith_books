package com.example.hadith_books

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews

class HadithDailyWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        const val PREFS_NAME = "hadith_daily_widget_prefs"
        const val KEY_TITLE = "title"
        const val KEY_TEXT = "text"
        const val KEY_SOURCE = "source"
        const val KEY_GRADE = "grade"
        const val KEY_BOOK_ID = "book_id"
        const val KEY_HADITH_ID = "hadith_id"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val component = ComponentName(context, HadithDailyWidgetProvider::class.java)
            val ids = manager.getAppWidgetIds(component)
            for (id in ids) {
                updateWidget(context, manager, id)
            }
        }

        private fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val title = prefs.getString(KEY_TITLE, "حديث اليوم") ?: "حديث اليوم"
            val hadithText = prefs.getString(
                KEY_TEXT,
                "«إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ، وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى»"
            ) ?: ""
            val source = prefs.getString(KEY_SOURCE, "صحيح البخاري • #1") ?: ""
            val grade = prefs.getString(KEY_GRADE, "صحيح") ?: ""
            val bookId = prefs.getInt(KEY_BOOK_ID, 1)
            val hadithId = prefs.getInt(KEY_HADITH_ID, 1)

            val views = RemoteViews(context.packageName, R.layout.hadith_daily_widget).apply {
                setTextViewText(R.id.widget_title, title)
                setTextViewText(R.id.widget_hadith_text, hadithText)
                setTextViewText(R.id.widget_source, source)

                if (grade.isNotBlank()) {
                    setTextViewText(R.id.widget_grade, grade)
                    setViewVisibility(R.id.widget_grade, View.VISIBLE)
                } else {
                    setViewVisibility(R.id.widget_grade, View.GONE)
                }

                val launchIntent = Intent(context, MainActivity::class.java).apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
                    putExtra(MainActivity.EXTRA_BOOK_ID, bookId)
                    putExtra(MainActivity.EXTRA_HADITH_ID, hadithId)
                }
                val pendingIntent = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
