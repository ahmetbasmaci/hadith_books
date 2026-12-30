import 'package:flutter/material.dart';

class ThemeColors extends ThemeExtension<ThemeColors> {
  final Color background;
  final Color primary;
  final Color secondary;
  final Color third;
  final Color natural;
  final Color success;
  final Color error;
  final Color warning;
  final Brightness brightness;
  final Color onError;
  final Color onSuccess;
  final Color surface;
  final Color onBackground;
  final Color copyBtn;
  final Color shareBtn;
  final Color favoriteBtn;
  final Color noteBtn;
  final Color sanadText;
  final Color propheticText;
  final Color gradeSahih;
  final Color gradeHasan;
  final Color gradeDaif;
  final Color noteSurface;

  const ThemeColors({
    required this.background,
    required this.primary,
    required this.secondary,
    required this.third,
    required this.natural,
    required this.success,
    required this.error,
    required this.warning,
    required this.brightness,
    required this.onError,
    required this.onSuccess,
    required this.surface,
    required this.onBackground,
    required this.copyBtn,
    required this.shareBtn,
    required this.favoriteBtn,
    required this.noteBtn,
    required this.sanadText,
    required this.propheticText,
    required this.gradeSahih,
    required this.gradeHasan,
    required this.gradeDaif,
    required this.noteSurface,
  });

  Color progress(double percent) {
    return percent > .66
        ? success
        : percent > .33
            ? warning
            : error;
  }

  @override
  ThemeColors copyWith({
    Color? background,
    Color? primary,
    Color? secondary,
    Color? third,
    Color? natural,
    Color? success,
    Color? error,
    Color? warning,
    Brightness? brightness,
    Color? onError,
    Color? onSuccess,
    Color? surface,
    Color? onBackground,
    Color? copyBtn,
    Color? shareBtn,
    Color? favoriteBtn,
    Color? noteBtn,
    Color? sanadText,
    Color? propheticText,
    Color? gradeSahih,
    Color? gradeHasan,
    Color? gradeDaif,
    Color? noteSurface,
  }) {
    return ThemeColors(
      background: background ?? this.background,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      third: third ?? this.third,
      natural: natural ?? this.natural,
      success: success ?? this.success,
      error: error ?? this.error,
      warning: warning ?? this.warning,
      brightness: brightness ?? this.brightness,
      onError: onError ?? this.onError,
      onSuccess: onSuccess ?? this.onSuccess,
      surface: surface ?? this.surface,
      onBackground: onBackground ?? this.onBackground,
      copyBtn: copyBtn ?? this.copyBtn,
      shareBtn: shareBtn ?? this.shareBtn,
      favoriteBtn: favoriteBtn ?? this.favoriteBtn,
      noteBtn: noteBtn ?? this.noteBtn,
      sanadText: sanadText ?? this.sanadText,
      propheticText: propheticText ?? this.propheticText,
      gradeSahih: gradeSahih ?? this.gradeSahih,
      gradeHasan: gradeHasan ?? this.gradeHasan,
      gradeDaif: gradeDaif ?? this.gradeDaif,
      noteSurface: noteSurface ?? this.noteSurface,
    );
  }

  @override
  ThemeColors lerp(ThemeExtension<ThemeColors>? other, double t) {
    if (other is! ThemeColors) return this;
    return ThemeColors(
      background: Color.lerp(background, other.background, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      third: Color.lerp(third, other.third, t)!,
      natural: Color.lerp(natural, other.natural, t)!,
      success: Color.lerp(success, other.success, t)!,
      error: Color.lerp(error, other.error, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      brightness: t < 0.5 ? brightness : other.brightness,
      onError: Color.lerp(onError, other.onError, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      copyBtn: Color.lerp(copyBtn, other.copyBtn, t)!,
      shareBtn: Color.lerp(shareBtn, other.shareBtn, t)!,
      favoriteBtn: Color.lerp(favoriteBtn, other.favoriteBtn, t)!,
      noteBtn: Color.lerp(noteBtn, other.noteBtn, t)!,
      sanadText: Color.lerp(sanadText, other.sanadText, t)!,
      propheticText: Color.lerp(propheticText, other.propheticText, t)!,
      gradeSahih: Color.lerp(gradeSahih, other.gradeSahih, t)!,
      gradeHasan: Color.lerp(gradeHasan, other.gradeHasan, t)!,
      gradeDaif: Color.lerp(gradeDaif, other.gradeDaif, t)!,
      noteSurface: Color.lerp(noteSurface, other.noteSurface, t)!,
    );
  }
}
