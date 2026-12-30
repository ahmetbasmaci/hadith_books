import 'package:flutter/material.dart';
import '../../core/core.dart';
import 'theme_colors.dart';

enum AppThemeMode {
  light,
  sepia,
  dark,
  amoled,
}

extension AppThemeModeExtension on AppThemeMode {
  String label(bool isArabic) {
    switch (this) {
      case AppThemeMode.light:
        return isArabic ? 'فاتح' : 'Light';
      case AppThemeMode.sepia:
        return isArabic ? 'ورقي دافئ' : 'Sepia Paper';
      case AppThemeMode.dark:
        return isArabic ? 'داكن' : 'Dark';
      case AppThemeMode.amoled:
        return isArabic ? 'ليلي عميق' : 'AMOLED';
    }
  }

  static AppThemeMode fromStorage(String? value) {
    switch (value) {
      case 'sepia':
        return AppThemeMode.sepia;
      case 'dark':
        return AppThemeMode.dark;
      case 'amoled':
        return AppThemeMode.amoled;
      case 'light':
      default:
        return AppThemeMode.light;
    }
  }
}

class AppThemes {
  static final List<ThemeData> themes = [
    themeFor(AppThemeMode.light),
    themeFor(AppThemeMode.sepia),
    themeFor(AppThemeMode.dark),
    themeFor(AppThemeMode.amoled),
  ];

  static ThemeColors get lightColor => const ThemeColors(
        brightness: Brightness.light,
        background: Color(0xFFF4F6F2),
        primary: Color(0xFF3E6234),
        secondary: Color(0xFF1B4D6E),
        third: Color(0xFF7EA15B),
        natural: Color(0xFF636870),
        success: Color(0xFF1B7F4B),
        error: Color(0xFFB4302A),
        warning: Color(0xFFB4690E),
        onError: Colors.white,
        onSuccess: Colors.white,
        surface: Colors.white,
        onBackground: Color(0xFF171C16),
        copyBtn: Color(0xFF28607A),
        shareBtn: Color(0xFF3E6234),
        favoriteBtn: Color(0xFF2E7D32),
        noteBtn: Color(0xFFA86A14),
        sanadText: Color(0xFF5D6A74),
        propheticText: Color(0xFF2A5423),
        gradeSahih: Color(0xFF1B7F4B),
        gradeHasan: Color(0xFF0E6BA8),
        gradeDaif: Color(0xFFB4690E),
        noteSurface: Color(0xFFFFF8E9),
      );

  static ThemeColors get sepiaColor => const ThemeColors(
        brightness: Brightness.light,
        background: Color(0xFFF1E8D6),
        primary: Color(0xFF425D31),
        secondary: Color(0xFF7A5226),
        third: Color(0xFF8C7242),
        natural: Color(0xFF6E6254),
        success: Color(0xFF2C6B42),
        error: Color(0xFFA3392A),
        warning: Color(0xFF9E6215),
        onError: Colors.white,
        onSuccess: Colors.white,
        surface: Color(0xFFFBF6EA),
        onBackground: Color(0xFF292017),
        copyBtn: Color(0xFF5E5343),
        shareBtn: Color(0xFF425D31),
        favoriteBtn: Color(0xFF3F6B36),
        noteBtn: Color(0xFF9A611C),
        sanadText: Color(0xFF7A6D5E),
        propheticText: Color(0xFF2C5021),
        gradeSahih: Color(0xFF2C6B42),
        gradeHasan: Color(0xFF285F82),
        gradeDaif: Color(0xFF9E6215),
        noteSurface: Color(0xFFF3E7CE),
      );

  static ThemeColors get darkColor => const ThemeColors(
        brightness: Brightness.dark,
        background: Color(0xFF111413),
        primary: Color(0xFFA8D88A),
        secondary: Color(0xFF8EC5EC),
        third: Color(0xFF92C26D),
        natural: Color(0xFF9BA1A8),
        success: Color(0xFF7ED9A4),
        error: Color(0xFFFFA395),
        warning: Color(0xFFFFC178),
        onError: Color(0xFF1F1F1F),
        onSuccess: Color(0xFF112417),
        surface: Color(0xFF1A1F1C),
        onBackground: Color(0xFFEDF1EB),
        copyBtn: Color(0xFF7EB4D4),
        shareBtn: Color(0xFFA8D88A),
        favoriteBtn: Color(0xFF8BD78A),
        noteBtn: Color(0xFFE5AE54),
        sanadText: Color(0xFF94A3AF),
        propheticText: Color(0xFFD2EE9E),
        gradeSahih: Color(0xFF6EE7A8),
        gradeHasan: Color(0xFF7CC4FA),
        gradeDaif: Color(0xFFF6C177),
        noteSurface: Color(0xFF27241B),
      );

  static ThemeColors get amoledColor => const ThemeColors(
        brightness: Brightness.dark,
        background: Color(0xFF000000),
        primary: Color(0xFFB2E294),
        secondary: Color(0xFF95CBF0),
        third: Color(0xFF9AD078),
        natural: Color(0xFF969CA3),
        success: Color(0xFF7EE0A6),
        error: Color(0xFFFFA699),
        warning: Color(0xFFFFC57D),
        onError: Color(0xFF141414),
        onSuccess: Color(0xFF0C1E12),
        surface: Color(0xFF101311),
        onBackground: Color(0xFFF2F5F0),
        copyBtn: Color(0xFF82B8D9),
        shareBtn: Color(0xFFB2E294),
        favoriteBtn: Color(0xFF91DD90),
        noteBtn: Color(0xFFECB35A),
        sanadText: Color(0xFF8F9CA8),
        propheticText: Color(0xFFD8F2A6),
        gradeSahih: Color(0xFF72EBAE),
        gradeHasan: Color(0xFF82C8FC),
        gradeDaif: Color(0xFFF8C77F),
        noteSurface: Color(0xFF1E1B13),
      );

  static ThemeColors colorsFor(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.light:
        return lightColor;
      case AppThemeMode.sepia:
        return sepiaColor;
      case AppThemeMode.dark:
        return darkColor;
      case AppThemeMode.amoled:
        return amoledColor;
    }
  }

  static ThemeData themeFor(AppThemeMode mode) => _setTheme(colorsFor(mode));

  static ThemeData _setTheme(ThemeColors themeColors) {
    final isDark = themeColors.brightness == Brightness.dark;
    final onPrimary = isDark ? const Color(0xFF12200B) : Colors.white;
    final onSecondary = isDark ? const Color(0xFF0A2239) : Colors.white;

    return ThemeData(
      extensions: <ThemeExtension<dynamic>>[themeColors],
      colorScheme: isDark
          ? ColorScheme.dark(
              primary: themeColors.primary,
              error: themeColors.error,
              secondary: themeColors.secondary,
              surface: themeColors.surface,
              onSurface: themeColors.onBackground,
              onPrimary: onPrimary,
              onSecondary: onSecondary,
              onError: themeColors.onError,
            )
          : ColorScheme.light(
              primary: themeColors.primary,
              error: themeColors.error,
              secondary: themeColors.secondary,
              surface: themeColors.surface,
              onSurface: themeColors.onBackground,
              onPrimary: onPrimary,
              onSecondary: onSecondary,
              onError: themeColors.onError,
            ),
      appBarTheme: _appBarTheme(themeColors),
      scaffoldBackgroundColor: themeColors.background,
      iconTheme: _appIconThemeData(themeColors),
      iconButtonTheme: _appIconButtonThemeData(themeColors),
      dialogTheme: _appDialogTheme(themeColors),
      listTileTheme: _appListTileThemeData(themeColors),
      cardTheme: _cardTheme(themeColors),
      elevatedButtonTheme: _elevatedButtonTheme(themeColors),
      textButtonTheme: _textButtonTheme(themeColors),
      textTheme: _textTheme(themeColors),
      sliderTheme: _sliderTheme(themeColors),
    );
  }

  static SliderThemeData _sliderTheme(ThemeColors themeColors) {
    return SliderThemeData(
      trackHeight: 3,
      trackShape: const RoundedRectSliderTrackShape(),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 15),
      valueIndicatorTextStyle: AppStyles.normal.bold.copyWith(color: themeColors.onBackground),
      valueIndicatorColor: themeColors.background,
      valueIndicatorShape: const PaddleSliderValueIndicatorShape(),
    );
  }

  static AppBarTheme _appBarTheme(ThemeColors themeColors) {
    return AppBarTheme(
      elevation: 0,
      backgroundColor: themeColors.background,
      titleTextStyle: AppStyles.titleMeduim.bold.copyWith(color: themeColors.onBackground),
      iconTheme: _appIconThemeData(themeColors),
    );
  }

  static IconThemeData _appIconThemeData(ThemeColors themeColors) {
    return IconThemeData(
      color: themeColors.secondary,
      size: AppSizes.smallIcon,
    );
  }

  static IconButtonThemeData _appIconButtonThemeData(ThemeColors themeColors) {
    return IconButtonThemeData(
      style: ButtonStyle(
        iconSize: WidgetStateProperty.all<double>(AppSizes.smallIcon),
        foregroundColor: WidgetStateProperty.all<Color>(themeColors.secondary),
      ),
    );
  }

  static ListTileThemeData _appListTileThemeData(ThemeColors themeColors) {
    return ListTileThemeData(
      tileColor: Colors.transparent,
      selectedColor: themeColors.primary,
      titleTextStyle: AppStyles.titleMeduim.copyWith(color: themeColors.onBackground),
      subtitleTextStyle: AppStyles.normal.copyWith(color: themeColors.onBackground),
      iconColor: themeColors.secondary,
    );
  }

  static DialogThemeData _appDialogTheme(ThemeColors themeColors) {
    return DialogThemeData(
      backgroundColor: themeColors.surface,
      elevation: 0,
    );
  }

  static CardThemeData _cardTheme(ThemeColors themeColors) {
    return CardThemeData(
      color: themeColors.surface,
      elevation: themeColors.brightness == Brightness.dark ? 1.5 : 2.5,
      shadowColor: Colors.black.withValues(alpha: themeColors.brightness == Brightness.dark ? 0.45 : 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
      ),
    );
  }

  static ElevatedButtonThemeData _elevatedButtonTheme(ThemeColors themeColors) {
    final onPrimary = themeColors.brightness == Brightness.dark ? const Color(0xFF12200B) : Colors.white;
    return ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.all<Color>(themeColors.primary),
        foregroundColor: WidgetStateProperty.all<Color>(onPrimary),
        minimumSize: WidgetStateProperty.all<Size>(const Size(64, 44)),
        padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: AppSizes.largeSpace, vertical: AppSizes.smallSpace + 2),
        ),
        shape: WidgetStateProperty.all<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
          ),
        ),
      ),
    );
  }

  static TextButtonThemeData _textButtonTheme(ThemeColors themeColors) {
    return TextButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.all<Color>(themeColors.natural),
        minimumSize: WidgetStateProperty.all<Size>(const Size(48, 44)),
        padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: AppSizes.mediumSpace, vertical: AppSizes.smallSpace),
        ),
        textStyle: WidgetStateProperty.all<TextStyle>(AppStyles.small.bold.copyWith(color: themeColors.natural)),
        shape: WidgetStateProperty.all<OutlinedBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.smallBorderRadius + 2),
          ),
        ),
      ),
    );
  }

  static TextTheme _textTheme(ThemeColors themeColors) {
    return TextTheme(
      bodyMedium: AppStyles.normal.copyWith(color: themeColors.onBackground),
    );
  }
}
