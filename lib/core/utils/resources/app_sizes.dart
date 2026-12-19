import 'package:flutter/material.dart';
import 'package:hadith_books/core/core.dart';

class AppSizes {
  AppSizes._();

  /// [16] screenPadding
  static double get screenPadding => 16.0;

  /// [8] screenPadding
  static double get smallScreenPadding => 8.0;

  /// [25] icon
  static double get icon => 25.0;

  /// [22] smallIcon
  static double get smallIcon => 22.0;

  /// [4] xsmallSpace
  static double get xsmallSpace => 4;

  /// [8] smallSpace
  static double get smallSpace => 8;

  /// [12] mediumSpace
  static double get mediumSpace => 12;

  /// [16] largeSpace
  static double get largeSpace => 16;

  /// [20] xLargeSpace
  static double get xLargeSpace => 20;

  /// [50] xxLargeSpace
  static double get xxLargeSpace => 50;

  /// [20] borderRadius
  static double get borderRadius => 20;

  /// [10] smallBorderRadius
  static double get smallBorderRadius => 10;

  /// [40] maxFontSize
  static double get maxFontSize => 40;

  /// [18] minFontSize
  static double get minFontSize => 15;

  /// [3] fontSizeDivisions
  static int get fontSizeDivisions => 5;

  /// [context.width * 0.2] appbarH
  static double appbarH(BuildContext context) => context.width * 0.2;
}
