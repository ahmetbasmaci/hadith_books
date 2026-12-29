import 'package:flutter/material.dart';

class ThemeColors {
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

  ThemeColors({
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
}
