import 'package:flutter/material.dart';
import '../../core/core.dart';
import 'theme_colors.dart';

class AppThemes {
  static List<ThemeData> themes = [_light, _dark].toList();

  static ThemeColors get lightColor => ThemeColors(
        brightness: Brightness.light,
        background: const Color(0xFFF5F5F5),
        primary: const Color.fromARGB(255, 76, 107, 50),
        secondary: const Color.fromARGB(255, 0, 75, 121),
        third: const Color(0xFFa3ee02),
        natural: const Color(0xFF6B6A7D),
        success: const Color.fromARGB(255, 25, 135, 76),
        error: const Color.fromARGB(255, 185, 42, 34),
        warning: const Color.fromARGB(255, 184, 106, 22),
        onError: Colors.white,
        onSuccess: Colors.white,
        surface: Colors.white,
        onBackground: const Color(0xFF1A1A1A),
        copyBtn: const Color.fromARGB(255, 37, 131, 185),
        shareBtn: const Color.fromARGB(255, 81, 37, 185),
        favoriteBtn: const Color.fromARGB(255, 68, 152, 28),
        noteBtn: const Color(0xFFC87A14),
        sanadText: const Color(0xFF5D6B7A),
        propheticText: const Color(0xFF2E5A27),
        gradeSahih: const Color(0xFF1B7F4B),
        gradeHasan: const Color(0xFF0E6BA8),
        gradeDaif: const Color(0xFFB4690E),
        noteSurface: const Color(0xFFFFF8E7),
      );

  static ThemeColors get darkColor => ThemeColors(
        brightness: Brightness.dark,
        background: const Color(0xFF121212),
        primary: const Color(0xFFb5e08c),
        secondary: const Color(0xFFA2CAF4),
        third: const Color(0xFFa3ee02),
        natural: const Color(0xFF9E9CB0),
        success: const Color(0xFF8BD7A0),
        error: const Color(0xFFFFAC9A),
        warning: const Color(0xFFFFB876),
        onError: const Color(0xFF1F1F1F),
        onSuccess: const Color(0xFF122316),
        surface: const Color(0xFF1E1E1E),
        onBackground: const Color(0xFFF2F2F2),
        copyBtn: const Color.fromARGB(255, 40, 84, 109),
        shareBtn: const Color.fromARGB(255, 109, 40, 84),
        favoriteBtn: const Color.fromARGB(255, 84, 185, 37),
        noteBtn: const Color(0xFFE5A94E),
        sanadText: const Color(0xFF94A3B8),
        propheticText: const Color(0xFFD5ED9F),
        gradeSahih: const Color(0xFF6EE7A8),
        gradeHasan: const Color(0xFF7CC4FA),
        gradeDaif: const Color(0xFFF6C177),
        noteSurface: const Color(0xFF2A261C),
      );

  static final ThemeData _light = _setTheme(lightColor);

  static final ThemeData _dark = _setTheme(darkColor);

  static ThemeData _setTheme(ThemeColors themeColors) {
    final isDark = themeColors.brightness == Brightness.dark;
    final onPrimary = isDark ? const Color(0xFF14210B) : Colors.white;
    final onSecondary = isDark ? const Color(0xFF0A2239) : Colors.white;

    return ThemeData(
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
      // textTheme: _appTextTheme(themeColors),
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
      trackShape: RoundedRectSliderTrackShape(),
      thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8),
      overlayShape: RoundSliderOverlayShape(overlayRadius: 15),
      valueIndicatorTextStyle: AppStyles.normal.bold.copyWith(color: themeColors.onBackground),
      valueIndicatorColor: themeColors.background,
      valueIndicatorShape: PaddleSliderValueIndicatorShape(),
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

  // static TextTheme _appTextTheme(ThemeColors themeColors) {
  //   String fontFamily = AppFonts.naskh.name;
  //   return TextTheme(
  //     titleLarge: TextStyle(fontFamily: fontFamily, fontSize: 23),
  //     titleMedium: TextStyle(fontFamily: fontFamily, fontSize: 21),
  //     bodyMedium: TextStyle(fontFamily: fontFamily, fontSize: 17),
  //   );
  // }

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
      backgroundColor: themeColors.background,
      elevation: 0,
    );
  }

  static CardThemeData _cardTheme(ThemeColors themeColors) {
    return CardThemeData(
      color: themeColors.surface,
      elevation: themeColors.brightness == Brightness.dark ? 2 : 3,
      shadowColor: Colors.black.withValues(alpha: themeColors.brightness == Brightness.dark ? 0.45 : 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
      ),
    );
  }

  static ElevatedButtonThemeData _elevatedButtonTheme(ThemeColors themeColors) {
    final onPrimary = themeColors.brightness == Brightness.dark ? const Color(0xFF14210B) : Colors.white;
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
      bodyMedium: AppStyles.normal.copyWith(color: themeColors.onBackground), //default theme
    );
  }
  

}
