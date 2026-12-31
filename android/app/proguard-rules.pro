# Flutter & platform keep rules
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.**

# Sqflite
-keep class com.tekartik.sqflite.** { *; }

# flutter_local_notifications + Gson generic TypeToken rules (prevents ScheduledNotificationBootReceiver R8 crash)
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes InnerClasses,EnclosingMethod
-keep class com.dexterous.** { *; }
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken { *; }
-keep public class * implements java.lang.reflect.Type

# Android Home Screen Widget provider
-keep class com.example.hadith_books.HadithDailyWidgetProvider { *; }
